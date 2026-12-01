#!/usr/bin/env python3
"""Tests for sync_question_images.py against a fake Drive and a fake Supabase
running on localhost. Run: python3 -m unittest tool/test_sync_question_images.py
"""
import contextlib
import copy
import http.server
import io
import json
import os
import sys
import tempfile
import threading
import unittest
import urllib.parse

JPEG = b'\xff\xd8\xff\xe0' + b'a' * 100
PNG = b'\x89PNG\r\n' + b'b' * 100
STATE = {}


class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _send(self, code, body=b'', ctype='application/octet-stream', extra=None):
        self.send_response(code)
        self.send_header('Content-Type', ctype)
        self.send_header('Content-Length', str(len(body)))
        for k, v in (extra or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        q = urllib.parse.parse_qs(u.query)
        if u.path == '/uc':
            fid = q['id'][0]
            if fid == 'JPG':
                return self._send(200, JPEG, 'image/jpeg')
            if fid == 'BIG':
                return self._send(200, JPEG + b'x' * (5 * 1024 * 1024), 'image/jpeg')
            if fid == 'CONFIRM':
                page = ('<html><form id="download-form" action="http://%s/confirm" '
                        'method="get"><input type="hidden" name="id" value="CONFIRM">'
                        '<input type="hidden" name="confirm" value="t">'
                        '<input type="hidden" name="uuid" value="u-1"></form></html>'
                        % self.headers['Host'])
                return self._send(200, page.encode(), 'text/html')
            if fid == 'PRIVATE':
                return self._send(303, b'', 'text/html',
                                  {'Location': '/signin'})
            return self._send(404)
        if u.path == '/confirm':
            ok = q.get('confirm') == ['t'] and q.get('uuid') == ['u-1']
            return self._send(200, PNG if ok else b'<html>no</html>',
                              'image/png' if ok else 'text/html')
        if u.path == '/signin':
            return self._send(200, b'<html>ServiceLogin accounts.google.com</html>',
                              'text/html')
        if u.path == '/rest/v1/questions':
            return self._send(200, json.dumps(STATE['rows']).encode(),
                              'application/json')
        return self._send(404)

    def do_POST(self):
        n = int(self.headers.get('Content-Length') or 0)
        body = self.rfile.read(n)
        if self.path.startswith('/storage/v1/object/list/'):
            return self._send(200, json.dumps(
                [{'name': k} for k in STATE['objects']]).encode(), 'application/json')
        if self.path.startswith('/storage/v1/object/question-images/'):
            name = urllib.parse.unquote(self.path.rsplit('/', 1)[1])
            STATE['objects'][name] = body
            STATE['uploads'].append(name)
            return self._send(200, b'{}', 'application/json')
        return self._send(404)

    def do_PATCH(self):
        n = int(self.headers.get('Content-Length') or 0)
        body = json.loads(self.rfile.read(n))
        rid = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query)['id'][0][3:]
        for r in STATE['rows']:
            if r['id'] == rid:
                r['payload'], r['active'] = body['payload'], body['active']
                STATE['patches'].append(rid)
        return self._send(204)


def row(rid, image_id, active=False, **payload):
    p = {'text': 't', 'options': ['a', 'b', 'c', 'd'], 'answer': 1,
         'imageId': image_id, 'bankId': 'omega-bank-' + rid}
    p.update(payload)
    return {'id': rid, 'payload': p, 'active': active}


server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Handler)
threading.Thread(target=server.serve_forever, daemon=True).start()
BASE = f'http://127.0.0.1:{server.server_port}'
os.environ.update(SYNC_DRIVE_BASE=BASE, SYNC_SHEETS_BASE=BASE,
                  SUPABASE_URL=BASE, SUPABASE_SERVICE_ROLE_KEY='k')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sync_question_images as s  # noqa: E402


def link(fid):
    return f'https://drive.google.com/file/d/{fid}/view?usp=sharing'


def run(csv_text, *extra):
    d = tempfile.mkdtemp()
    path = os.path.join(d, 'a.csv')
    open(path, 'w').write(csv_text)
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        rc = s.main(['--csv', path, '--cache-dir', os.path.join(d, 'c'), *extra])
    return rc, out.getvalue()


class SyncTest(unittest.TestCase):
    def setUp(self):
        STATE.clear()
        STATE.update(objects={}, uploads=[], patches=[], rows=[
            row('r1', 'img_jpg'),
            row('r2', 'img_confirm'),
            row('r3', 'img_jpg2', needsReview=True),
            row('r4', 'img_off', active=False, answer=None),
            row('r5', 'no_link'),
        ])

    CSV = ('image_main_id,google_drive_link\n'
           f'img_jpg,{link("JPG")}\n'
           f'img_confirm,{link("CONFIRM")}\n'
           f'img_jpg2,{link("JPG")}\n'
           f'img_off,{link("JPG")}\n')

    def test_upload_attach_and_activate(self):
        rc, out = run(self.CSV)
        self.assertEqual(rc, 0, out)
        self.assertEqual(STATE['objects']['img_jpg.jpg'], JPEG)
        self.assertEqual(STATE['objects']['img_confirm.png'], PNG)  # confirm page
        rows = {r['id']: r for r in STATE['rows']}
        self.assertEqual(rows['r1']['payload']['imagePath'], 'img_jpg.jpg')
        self.assertTrue(rows['r1']['active'])
        self.assertTrue(rows['r2']['active'])
        # flagged and answerless rows get the picture but stay off
        self.assertEqual(rows['r3']['payload']['imagePath'], 'img_jpg2.jpg')
        self.assertFalse(rows['r3']['active'])
        self.assertFalse(rows['r4']['active'])
        # a row whose id is not in the sheet is reported, not touched
        self.assertNotIn('imagePath', rows['r5']['payload'])
        self.assertIn('no_link', out)

    def test_rerun_is_a_no_op(self):
        run(self.CSV)
        before = copy.deepcopy(STATE['rows'])
        STATE['uploads'].clear()
        STATE['patches'].clear()
        rc, out = run(self.CSV)
        self.assertEqual(rc, 0)
        self.assertEqual(STATE['uploads'], [])
        self.assertEqual(STATE['patches'], [])
        self.assertEqual(STATE['rows'], before)

    def test_admin_switched_off_row_is_not_turned_back_on(self):
        run(self.CSV)
        for r in STATE['rows']:
            if r['id'] == 'r1':
                r['active'] = False
        STATE['patches'].clear()
        run(self.CSV)
        self.assertFalse([r for r in STATE['rows'] if r['id'] == 'r1'][0]['active'])
        self.assertEqual(STATE['patches'], [])

    def test_dry_run_changes_nothing(self):
        before = copy.deepcopy(STATE['rows'])
        rc, out = run(self.CSV, '--dry-run')
        self.assertEqual(STATE['uploads'], [])
        self.assertEqual(STATE['patches'], [])
        self.assertEqual(STATE['rows'], before)
        self.assertIn('DRY RUN', out)

    def test_failures_are_reported_and_do_not_stop_the_rest(self):
        csv_text = (self.CSV + f'img_private,{link("PRIVATE")}\n'
                    f'img_big,{link("BIG")}\n')
        rc, out = run(csv_text)
        self.assertEqual(rc, 1)
        self.assertIn('img_private: not shared', out)
        self.assertIn('img_big: too large', out)
        self.assertIn('img_jpg.jpg', STATE['objects'])

    def test_duplicate_id_with_two_links_is_not_guessed(self):
        csv_text = (self.CSV + f'dup,{link("JPG")}\ndup,{link("CONFIRM")}\n')
        rc, out = run(csv_text)
        self.assertEqual(rc, 1)
        self.assertNotIn('dup.jpg', STATE['objects'])
        self.assertNotIn('dup.png', STATE['objects'])
        self.assertIn('lists the id twice', out)

    def test_overrides_settle_a_duplicate(self):
        csv_text = (self.CSV + f'dup,{link("JPG")}\ndup,{link("CONFIRM")}\n')
        d = tempfile.mkdtemp()
        ov = os.path.join(d, 'o.csv')
        open(ov, 'w').write(f'image_id,drive_link\ndup,{link("CONFIRM")}\n')
        rc, out = run(csv_text, '--overrides', ov)
        self.assertEqual(rc, 0, out)
        self.assertEqual(STATE['objects']['dup.png'], PNG)

    def test_existing_object_is_not_uploaded_again(self):
        STATE['objects']['img_jpg.jpg'] = b'old'
        run(self.CSV)
        self.assertEqual(STATE['objects']['img_jpg.jpg'], b'old')
        self.assertEqual(
            [r for r in STATE['rows'] if r['id'] == 'r1'][0]['payload']['imagePath'],
            'img_jpg.jpg')

    def test_sheet_url_to_csv_export(self):
        self.assertEqual(
            s.sheet_csv_url('https://docs.google.com/spreadsheets/d/ABC-1/edit?gid=42#gid=42'),
            f'{BASE}/spreadsheets/d/ABC-1/export?format=csv&gid=42')

    def test_drive_ids(self):
        self.assertEqual(s.drive_file_id('https://drive.google.com/file/d/abc_-1/view?usp=sharing'), 'abc_-1')
        self.assertEqual(s.drive_file_id('https://drive.google.com/open?id=xyz'), 'xyz')
        self.assertIsNone(s.drive_file_id('https://example.com/x'))


if __name__ == '__main__':
    unittest.main()
