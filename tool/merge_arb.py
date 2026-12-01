#!/usr/bin/env python3
"""Merge a JSON file {key: [en, ar]} into the ARB files.
Usage: python3 tool/merge_arb.py strings.json
Keys whose value contains {name} placeholders get an @key block automatically.
"""
import json, re, sys, collections
src = json.load(open(sys.argv[1], encoding='utf-8'))
for lang, idx in (('en', 0), ('ar', 1)):
    p = f'lib/core/l10n/arb/app_{lang}.arb'
    d = json.load(open(p, encoding='utf-8'), object_pairs_hook=collections.OrderedDict)
    for k, v in src.items():
        d[k] = v[idx]
        if lang == 'en':
            ph = re.findall(r'\{(\w+)\}', v[0])
            if ph:
                d['@' + k] = {'placeholders': {n: {'type': 'String'} for n in dict.fromkeys(ph)}}
    json.dump(d, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
    open(p, 'a').write('\n')
print('merged', len(src))
