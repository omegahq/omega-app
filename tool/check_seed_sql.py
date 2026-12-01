#!/usr/bin/env python3
"""Split a migration the way the Supabase CLI does (on semicolons outside
quotes and comments) and check every statement is complete.

Usage: python3 tool/check_seed_sql.py supabase/migrations/20261201000006_questions_bank.sql
"""
import json, re, sys


def split(sql):
    stmts, cur, i, n = [], [], 0, len(sql)
    while i < n:
        c = sql[i]
        if sql.startswith('--', i):
            j = sql.find('\n', i)
            i = n if j < 0 else j
            continue
        if c == "'":
            j = i + 1
            while True:
                k = sql.index("'", j)
                if sql.startswith("''", k):
                    j = k + 2
                    continue
                break
            cur.append(sql[i:k + 1]); i = k + 1; continue
        m = re.match(r'\$[A-Za-z_]*\$', sql[i:])
        if m:
            tag = m.group(0)
            k = sql.index(tag, i + len(tag))
            cur.append(sql[i:k + len(tag)]); i = k + len(tag); continue
        if c == ';':
            stmts.append(''.join(cur).strip()); cur = []; i += 1; continue
        cur.append(c); i += 1
    rest = ''.join(cur).strip()
    if rest:
        raise SystemExit('trailing text without a semicolon: ' + rest[:80])
    return stmts


def main(path):
    sql = open(path, encoding='utf-8').read()
    stmts = split(sql)
    inserts = [s for s in stmts if s.startswith('insert into public.questions')]
    others = [s for s in stmts if not s.startswith('insert into public.questions')]
    bad = [s[:90] for s in inserts
           if not re.search(r'\n?on conflict \(bank_id\) do nothing$', s)
           or s.count('insert into') != 1]
    if bad:
        raise SystemExit('incomplete inserts: %r' % bad[:3])
    assert sql.count(';') == len(stmts), 'semicolon inside a literal'
    ids = set()
    for s in inserts:
        m = re.search(r"::jsonb, (true|false), '([^']+)'\)\s+on conflict", s)
        assert m, s[:90]
        ids.add(m.group(2))
        payload = re.search(r"values \('[^']+', '(.*)'::jsonb", s, re.S).group(1)
        json.loads(payload.replace("''", "'"))
    assert len(ids) == len(inserts), 'duplicate bank_id'
    print('statements:', len(stmts), 'inserts:', len(inserts),
          'other:', len(others), 'max bytes:', max(len(s) for s in stmts))
    for o in others:
        print('  other:', o.split('\n')[0][:80])


main(sys.argv[1])
