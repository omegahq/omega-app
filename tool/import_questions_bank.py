#!/usr/bin/env python3
"""Generate the question-bank seed migration from the Omega workbook.

Usage:
    python3 tool/import_questions_bank.py path/to/Omega_Bank.xlsx

Reads the " Questions" and "Assets " sheets and writes
supabase/migrations/20261201000006_questions_bank.sql.

One row of the sheet becomes one row of public.questions:

    kind     assessment-<skill>   (problem_solving maps to assessment-problem)
    payload  the question in both languages plus its metadata
    active   false when the question cannot be answered without an image that
             is not hosted yet, or when the sheet is inconsistent
    bank_id  omega-bank-NNN, stable and used for idempotent seeding

Optional sheet columns study_text_en and study_text_ar become payload keys
studyText and studyTextAR: text shown only while the picture or story is up
(the question text is shown after it hides). Without them nothing extra is
shown while studying.

The payload keeps the keys the reasoning game already reads
(text, textAR, options, optionsAR, answer) so one shape serves every kind.
"""
import json
import sys
import textwrap

import openpyxl

SKILLS = {
    'memory': 'assessment-memory',
    'attention': 'assessment-attention',
    'problem_solving': 'assessment-problem',
    'visual': 'assessment-visual',
    'reasoning': 'assessment-reasoning',
}

def text(value):
    """Cell to trimmed string, with 5.0 rendered as 5."""
    if value is None:
        return ''
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    return str(value).strip()


def number(value):
    """Cell to int, or None when it is missing, zero or not a number."""
    if isinstance(value, bool) or value is None:
        return None
    if isinstance(value, (int, float)):
        n = int(value)
        return n if n > 0 else None
    return None


def load(path):
    wb = openpyxl.load_workbook(path, data_only=True)
    rows = list(wb[' Questions'].iter_rows(values_only=True))
    header = [text(h) or None for h in rows[0]]
    records = [
        dict(zip(header, r)) for r in rows[1:]
        if any(v not in (None, '') for v in r)
    ]
    assets = {}
    for r in list(wb['Assets '].iter_rows(values_only=True))[1:]:
        if r and r[0]:
            assets[text(r[0])] = text(r[1]) if len(r) > 1 else ''
    return records, assets


def convert(record, index, assets, notes):
    """One sheet row to a (kind, payload, active, bank_id) tuple."""
    skill = text(record['skill'])
    kind = SKILLS.get(skill)
    if kind is None:
        raise SystemExit(f'row {index}: unknown skill {skill!r}')

    options = [text(record[f'option_{k}_en']) for k in range(1, 5)]
    options_ar = [text(record[f'option_{k}_ar']) for k in range(1, 5)]
    answer_raw = record['correct_option']
    repaired = False
    unresolved = False

    # 19 rows store the two option columns the wrong way round: the Arabic (or
    # emoji) options sit in the English column and are complete, while the
    # English labels sit in the Arabic column shifted one to the right, with
    # the last one missing. That missing label is the correct answer, which is
    # why those rows carry the answer as text. Rebuild the list from the two
    # columns and the answer text, and say so in the payload. The repair only
    # applies when the shape actually fits: an empty first cell in the Arabic
    # column, four Arabic/emoji options in the English column, and an answer
    # text that is not already one of the shifted labels.
    shifted_labels = [o for o in options if o]
    arabic_options = options  # the English column holds the Arabic/emoji list
    if (not options_ar[0] and options[0]
            and all(text(record[f'option_{k}_ar']) for k in range(2, 5))
            and all(text(record[f'option_{k}_en']) for k in range(1, 5))
            and text(answer_raw)
            and text(answer_raw).lower() not in
            [o.lower() for o in shifted_labels]):
        # The English labels sit in the Arabic column from option 2 onwards,
        # so option i in English is the Arabic column's cell i+1. The last
        # English label is the one the sheet left out, and that is exactly the
        # answer text.
        options = [options_ar[1], options_ar[2], options_ar[3], text(answer_raw)]
        options_ar = arabic_options
        answer = 3
        repaired = True
        notes['repaired'] += 1
    elif isinstance(answer_raw, (int, float)) and not isinstance(answer_raw, bool):
        n = int(answer_raw)
        if 1 <= n <= 4:
            answer = n - 1
        else:
            answer = -1
            unresolved = True
    else:
        # A text answer on a row whose columns are fine: match it against the
        # options in either language before giving up.
        wanted = text(answer_raw).lower()
        answer = -1
        for lang, opts in (('en', options), ('ar', options_ar)):
            for i, opt in enumerate(opts):
                if opt and opt.lower() == wanted:
                    answer = i
                    break
            if answer >= 0:
                break
        if answer < 0:
            unresolved = True
            notes['unresolved_answer'] += 1

    image_id = text(record['image_main_id']) or None
    image_url = assets.get(image_id or '', '') or None
    if image_id and image_id not in assets:
        notes['image_without_link'] += 1

    payload = {
        'text': text(record['text_en']),
        'textAR': text(record['text_ar']),
        'options': options,
        'optionsAR': options_ar,
        'answer': answer,
        'hint': text(record['hint_en']),
        'hintAR': text(record['hint_ar']),
        'explanation': text(record['explanation_en']),
        'explanationAR': text(record['explanation_ar']),
        'story': text(record['story_en']),
        'storyAR': text(record['story_ar']),
        'ageGroup': text(record['age_group']),
        'difficulty': text(record['difficulty']),
        'points': number(record['points']),
        'exposureSeconds': number(record['exposure_time']),
        'timeLimitSeconds': number(record['time_limit']),
        'imageId': image_id,
        'imageUrl': image_url,
        'bankId': f'omega-bank-{index:03d}',
    }
    # Optional sheet columns: text shown only while the picture or story is up.
    for col, key in (('study_text_en', 'studyText'), ('study_text_ar', 'studyTextAR')):
        value = text(record.get(col))
        if value:
            payload[key] = value
    if repaired:
        payload['repaired'] = True
    if unresolved:
        payload['needsReview'] = True
        payload['answerRaw'] = text(answer_raw)
        notes['needs_review'] += 1

    # A question that asks about a picture cannot be answered until that
    # picture is hosted somewhere the app can load, and one with no resolved
    # answer cannot be marked correct. Both stay in the bank, inactive, so an
    # admin can finish them in the editor.
    active = answer >= 0 and image_id is None
    if image_id is not None:
        notes['needs_image'] += 1
    if not active:
        notes['inactive'] += 1
    return kind, payload, active, payload['bankId']


def sql_literal(value):
    return "'" + value.replace("'", "''") + "'"


def render(rows):
    head = textwrap.dedent('''\
        -- Omega question bank seed.
        --
        -- Generated from the product workbook by
        -- tool/import_questions_bank.py, so re-run that script against an updated
        -- sheet instead of editing this file by hand.
        --
        -- One row per question. kind is assessment-<skill>, and the payload keeps
        -- the keys the reasoning game already reads (text, textAR, options,
        -- optionsAR, answer) plus the bank metadata (age group, difficulty,
        -- points, exposure and time limits, hint, explanation, story, image).
        --
        -- active = false means the row is stored but not served to the app:
        -- either it needs an image that is not hosted yet (imageUrl points at
        -- the workbook Drive link) or the sheet did not say which option is
        -- correct (needsReview + answerRaw). Admins fix and activate those in
        -- the question bank editor in the app.
        --
        -- Idempotent: bank_id is unique, so re-running the push does nothing.
        -- To re-seed a row after the sheet changes, delete it by bank_id first.

        alter table public.questions add column if not exists bank_id text;

        create unique index if not exists questions_bank_id_key
          on public.questions (bank_id);

        -- One complete insert per row. The Supabase CLI splits a migration
        -- on semicolons and has a size limit per statement, so a single
        -- 600 KB insert (or a conflict clause split from its insert) fails.
        ''')
    body = []
    for kind, payload, active, bank_id in rows:
        # A literal semicolon in question text is written as the JSON escape
        # \u003b, which jsonb reads back as ';'. Then the only semicolons in
        # the file are statement terminators, so even a splitter that ignores
        # quotes cuts in the right places.
        lit = sql_literal(
            json.dumps(payload, ensure_ascii=False).replace(';', '\\u003b'))
        # A semicolon outside a string would split the statement early; the
        # only ones allowed are the terminators below (checked by the test).
        body.append(
            'insert into public.questions (kind, payload, active, bank_id)\n'
            'values ({}, {}::jsonb, {}, {})\n'
            'on conflict (bank_id) do nothing;\n'.format(
                sql_literal(kind), lit,
                'true' if active else 'false', sql_literal(bank_id)))
    return head + '\n'.join(body)


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    records, assets = load(sys.argv[1])
    notes = {'repaired': 0, 'unresolved_answer': 0, 'needs_review': 0,
             'needs_image': 0, 'image_without_link': 0, 'inactive': 0}
    rows = [convert(r, i, assets, notes) for i, r in enumerate(records, start=1)]
    out = 'supabase/migrations/20261201000006_questions_bank.sql'
    with open(out, 'w', encoding='utf-8') as f:
        f.write(render(rows))
    per_kind = {}
    for kind, _, active, _ in rows:
        total, live = per_kind.get(kind, (0, 0))
        per_kind[kind] = (total + 1, live + (1 if active else 0))
    print(f'wrote {out}: {len(rows)} questions')
    for kind in sorted(per_kind):
        total, live = per_kind[kind]
        print(f'  {kind:24s} {total:4d} rows, {live:4d} active')
    print('notes:', notes)


if __name__ == '__main__':
    main()
