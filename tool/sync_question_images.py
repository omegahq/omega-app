#!/usr/bin/env python3
"""Download the question pictures from the Assets sheet, upload them to the
Supabase Storage bucket and attach them to the question rows.

    export SUPABASE_URL=https://<ref>.supabase.co
    export SUPABASE_SERVICE_ROLE_KEY=<service role key>   # never commit it
    python3 tool/sync_question_images.py --sheet '<sheet url>' --dry-run
    python3 tool/sync_question_images.py --sheet '<sheet url>'

The sheet must be shared so anyone with the link can view it, and so must
each Drive file. Standard library only, so it runs in a bare NixOS dev shell.

For every row of the Assets sheet (image_main_id, google_drive_link):
  1. download the Drive file (handles the "can't scan for viruses" page that
     Drive shows for larger files), check it is a JPEG, PNG or WebP of at
     most 5 MB, and keep it in --cache-dir;
  2. upload it to the public bucket question-images as <image_main_id>.<ext>
     (skipped when that object already exists, unless --force);
  3. set payload.imagePath on every question whose payload.imageId matches,
     and turn the row on when it was off only because it had no picture
     (needs a valid answer, four options and no needsReview flag).

Re-running is safe: finished uploads and finished rows are skipped, so it
resumes where it stopped. --dry-run downloads and checks the files and reads
the database, but uploads and updates nothing. Without credentials, --dry-run
only checks the downloads.

Needs migration 20261201000007_question_images.sql applied first.
Exit code 1 when any picture failed, so a wrapper can notice.
"""
import argparse
import csv
import http.cookiejar
import io
import json
import os
import re
import sys
import threading
import urllib.error
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor

BUCKET = 'question-images'
MAX_BYTES = 5 * 1024 * 1024
DRIVE = os.environ.get('SYNC_DRIVE_BASE', 'https://drive.google.com')
SHEETS = os.environ.get('SYNC_SHEETS_BASE', 'https://docs.google.com')
UA = 'Mozilla/5.0 (omega question image sync)'


class Failure(Exception):
    pass


def sniff_ext(b):
    if b[:3] == b'\xff\xd8\xff':
        return 'jpg'
    if b[:4] == b'\x89PNG':
        return 'png'
    if b[:4] == b'RIFF' and b[8:12] == b'WEBP':
        return 'webp'
    return None


# ----------------------------------------------------------------- sheet

def sheet_csv_url(sheet):
    m = re.search(r'/spreadsheets/d/([\w-]+)', sheet)
    if not m:
        raise SystemExit('--sheet must be a Google Sheets URL')
    gid = re.search(r'[?&#]gid=(\d+)', sheet)
    url = f'{SHEETS}/spreadsheets/d/{m.group(1)}/export?format=csv'
    return url + (f'&gid={gid.group(1)}' if gid else '')


def read_assets(csv_text):
    """[(image_id, drive_link)] in sheet order, blank rows dropped."""
    out = []
    for i, row in enumerate(csv.reader(io.StringIO(csv_text))):
        if i == 0 and row and row[0].strip().lower() in ('image_main_id', 'image_id'):
            continue
        if row and row[0].strip():
            out.append((row[0].strip(), row[1].strip() if len(row) > 1 else ''))
    return out


def drive_file_id(link):
    m = re.search(r'/d/([\w-]+)', link) or re.search(r'[?&]id=([\w-]+)', link)
    return m.group(1) if m else None


# ----------------------------------------------------------------- drive

def _opener():
    jar = http.cookiejar.CookieJar()
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(jar))


def _get(opener, url):
    req = urllib.request.Request(url, headers={'User-Agent': UA})
    with opener.open(req, timeout=90) as r:
        return r.geturl(), r.read()


def download_drive(file_id):
    """Bytes of a Drive file shared by link. Raises Failure with the reason."""
    op = _opener()
    try:
        final, body = _get(op, f'{DRIVE}/uc?export=download&id={file_id}')
        if sniff_ext(body) is None:
            text = body[:200000].decode('utf-8', 'ignore')
            form = re.search(r'<form[^>]*id="download-form"[^>]*action="([^"]+)"',
                             text)
            if form:
                fields = dict(re.findall(
                    r'<input[^>]*type="hidden"[^>]*name="([^"]+)"[^>]*value="([^"]*)"',
                    text))
                action = form.group(1).replace('&amp;', '&')
                final, body = _get(op, action + '?' + urllib.parse.urlencode(fields))
            elif 'accounts.google.com' in final or 'ServiceLogin' in text:
                raise Failure('not shared: the file asks for a Google sign-in. '
                              'Set sharing to "Anyone with the link"')
        if sniff_ext(body) is None:
            raise Failure('Drive did not return an image (quota or sharing)')
    except urllib.error.HTTPError as e:
        raise Failure(f'Drive answered HTTP {e.code}')
    except urllib.error.URLError as e:
        raise Failure(f'network error: {e.reason}')
    return body


def fetch_image(image_id, link, cache_dir):
    """(ext, bytes) from the cache or Drive. Raises Failure.

    The cache is keyed by the Drive file id, not the image id, so changing
    which file an id points at (an override) never serves a stale picture."""
    fid = drive_file_id(link)
    if not fid:
        raise Failure('the sheet link has no Drive file id')
    if cache_dir:
        for ext in ('jpg', 'png', 'webp'):
            path = os.path.join(cache_dir, f'{fid}.{ext}')
            if os.path.isfile(path):
                with open(path, 'rb') as f:
                    return ext, f.read()
    body = download_drive(fid)
    ext = sniff_ext(body)
    if len(body) > MAX_BYTES:
        raise Failure(f'too large: {len(body) / 1048576:.1f} MB, the limit is 5 MB')
    if cache_dir:
        os.makedirs(cache_dir, exist_ok=True)
        with open(os.path.join(cache_dir, f'{fid}.{ext}'), 'wb') as f:
            f.write(body)
    return ext, body


# -------------------------------------------------------------- supabase

class Supabase:
    def __init__(self, url, key):
        self.url = url.rstrip('/')
        self.h = {'Authorization': f'Bearer {key}', 'apikey': key}

    def _req(self, method, path, body=None, headers=None, ctype=None):
        h = dict(self.h)
        h.update(headers or {})
        if ctype:
            h['Content-Type'] = ctype
        req = urllib.request.Request(self.url + path, data=body, method=method,
                                     headers=h)
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            detail = e.read()[:300].decode('utf-8', 'ignore')
            raise Failure(f'{method} {path.split("?")[0]} -> HTTP {e.code} {detail}')

    def list_objects(self):
        names, offset = set(), 0
        while True:
            body = json.dumps({'prefix': '', 'limit': 1000, 'offset': offset}).encode()
            page = json.loads(self._req(
                'POST', f'/storage/v1/object/list/{BUCKET}', body,
                ctype='application/json'))
            names.update(o['name'] for o in page if o.get('name'))
            if len(page) < 1000:
                return names
            offset += 1000

    def upload(self, name, ext, data):
        mime = {'jpg': 'image/jpeg', 'png': 'image/png', 'webp': 'image/webp'}[ext]
        self._req('POST', f'/storage/v1/object/{BUCKET}/{urllib.parse.quote(name)}',
                  data, {'x-upsert': 'true', 'cache-control': 'max-age=86400'}, mime)

    def rows_with_image_id(self):
        rows, offset = [], 0
        while True:
            q = urllib.parse.urlencode({
                'select': 'id,payload,active',
                'payload->>imageId': 'not.is.null',
                'order': 'created_at',
                'limit': 1000, 'offset': offset})
            page = json.loads(self._req('GET', f'/rest/v1/questions?{q}'))
            rows.extend(page)
            if len(page) < 1000:
                return rows
            offset += 1000

    def patch_row(self, row_id, payload, active):
        body = json.dumps({'payload': payload, 'active': active}).encode()
        self._req('PATCH', '/rest/v1/questions?' + urllib.parse.urlencode(
            {'id': f'eq.{row_id}'}), body, {'Prefer': 'return=minimal'},
            'application/json')


# ------------------------------------------------------------------ plan

def can_activate(payload):
    """A row that was off only for want of a picture can go live."""
    opts = payload.get('options')
    ans = payload.get('answer')
    return (payload.get('needsReview') is not True
            and isinstance(opts, list) and len(opts) == 4
            and all(isinstance(o, str) and o.strip() for o in opts)
            and isinstance(ans, int) and not isinstance(ans, bool)
            and 0 <= ans <= 3)


def plan_row(row, object_name, activate):
    """(new_payload, new_active) or None when the row is already done."""
    payload = dict(row['payload'])
    had_path = bool(payload.get('imagePath'))
    active = bool(row['active'])
    new_active = active
    if not had_path and not active and activate and can_activate(payload):
        new_active = True
    if payload.get('imagePath') == object_name and new_active == active:
        return None
    payload['imagePath'] = object_name
    return payload, new_active


# ------------------------------------------------------------------ main

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    src = ap.add_mutually_exclusive_group(required=True)
    src.add_argument('--sheet', help='Google Sheets URL of the Assets sheet')
    src.add_argument('--csv', help='Assets sheet exported as a CSV file')
    ap.add_argument('--cache-dir', default='.question-images-cache')
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--force', action='store_true',
                    help='upload again even when the object exists')
    ap.add_argument('--no-activate', action='store_true',
                    help='attach pictures but leave rows inactive')
    ap.add_argument('--overrides', metavar='CSV',
                    help='image_id,drive_link rows that replace or add to the '
                         'sheet (see tool/question_image_overrides.csv)')
    ap.add_argument('--only', help='comma separated image ids')
    ap.add_argument('--workers', type=int, default=4)
    a = ap.parse_args(argv)

    if a.csv:
        with open(a.csv, encoding='utf-8') as f:
            csv_text = f.read()
    else:
        try:
            _, raw = _get(_opener(), sheet_csv_url(a.sheet))
        except urllib.error.URLError as e:
            raise SystemExit(f'could not read the sheet: {e}. Is it shared with '
                             '"Anyone with the link"?')
        csv_text = raw.decode('utf-8')
    listed = {}
    for image_id, link in read_assets(csv_text):
        listed.setdefault(image_id, []).append(link)
    overrides = {}
    if a.overrides:
        with open(a.overrides, encoding='utf-8') as f:
            overrides = dict(read_assets(f.read()))
    assets, notes, ambiguous = [], [], []
    for image_id, links in listed.items():
        if image_id in overrides:
            if len(set(links)) > 1 or links[0] != overrides[image_id]:
                notes.append(f'{image_id}: link taken from the overrides file')
            assets.append((image_id, overrides[image_id]))
        elif len(set(links)) > 1:
            ambiguous.append((image_id, links))
        else:
            assets.append((image_id, links[0]))
    for image_id, link in overrides.items():
        if image_id not in listed:
            notes.append(f'{image_id}: added by the overrides file')
            assets.append((image_id, link))
    if a.only:
        want = {x.strip() for x in a.only.split(',')}
        assets = [x for x in assets if x[0] in want]

    url, key = os.environ.get('SUPABASE_URL'), os.environ.get('SUPABASE_SERVICE_ROLE_KEY')
    sb = Supabase(url, key) if url and key else None
    if sb is None and not a.dry_run:
        raise SystemExit('set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY '
                         '(or use --dry-run to only check the downloads)')
    existing = sb.list_objects() if sb else set()
    rows = sb.rows_with_image_id() if sb else []
    by_id = {}
    for r in rows:
        by_id.setdefault(r['payload'].get('imageId'), []).append(r)

    lock = threading.Lock()
    stats = {'uploaded': 0, 'present': 0, 'rows': 0, 'activated': 0}
    failures = []

    def say(msg):
        with lock:
            print(msg, flush=True)

    def work(item):
        image_id, link = item
        try:
            stem = {n.rsplit('.', 1)[0]: n for n in existing}
            if image_id in stem and not a.force:
                name = stem[image_id]
                say(f'= {image_id}: already in the bucket as {name}')
                with lock:
                    stats['present'] += 1
            else:
                ext, data = fetch_image(image_id, link, a.cache_dir)
                name = f'{image_id}.{ext}'
                if a.dry_run:
                    say(f'+ {image_id}: ok, {len(data) // 1024} KB {ext} '
                        '(dry run, not uploaded)')
                else:
                    sb.upload(name, ext, data)
                    say(f'+ {image_id}: uploaded {len(data) // 1024} KB as {name}')
                with lock:
                    stats['uploaded'] += 1
            for row in by_id.get(image_id, []):
                plan = plan_row(row, name, not a.no_activate)
                if plan is None:
                    continue
                payload, active = plan
                turned_on = active and not row['active']
                if not a.dry_run:
                    sb.patch_row(row['id'], payload, active)
                with lock:
                    stats['rows'] += 1
                    stats['activated'] += 1 if turned_on else 0
                say(f'  row {payload.get("bankId", row["id"])}: imagePath set'
                    + (', turned on' if turned_on else ''))
        except Failure as e:
            with lock:
                failures.append((image_id, str(e), link))
            say(f'! {image_id}: {e}')

    with ThreadPoolExecutor(max_workers=max(1, a.workers)) as ex:
        list(ex.map(work, assets))

    sheet_ids = {x[0] for x in assets} | {x[0] for x in ambiguous}
    waiting = [r for r in rows
               if r['payload'].get('imageId') not in sheet_ids
               and not r['payload'].get('imagePath')] if not a.only else []
    mode = 'DRY RUN, nothing was changed. ' if a.dry_run else ''
    print(f'\n{mode}Summary')
    print(f'  pictures uploaded: {stats["uploaded"]}'
          f'   already in bucket: {stats["present"]}'
          f'   failed: {len(failures)}')
    if sb:
        print(f'  rows updated: {stats["rows"]}   rows turned on: {stats["activated"]}')
    for n in notes:
        print('  note:', n)
    if ambiguous:
        print('  skipped, the sheet lists the id twice with different links '
              '(pick one in an overrides file):')
        for image_id, links in ambiguous:
            print(f'    {image_id}: ' + '  |  '.join(links))
    if failures:
        print('  failures:')
        for image_id, why, link in sorted(failures):
            print(f'    {image_id}: {why}\n      {link}')
    if waiting:
        print('  rows that name a picture the sheet does not list:')
        for r in waiting:
            p = r['payload']
            print(f'    {p.get("bankId", r["id"])}: imageId {p.get("imageId")!r}')
    return 1 if (failures or ambiguous) else 0


if __name__ == '__main__':
    sys.exit(main())
