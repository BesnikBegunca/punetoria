"""Pyet App Store Connect a ekziston aplikacioni, para se të fillojë ndërtimi i gjatë.

Repoja është publike: në log dalin vetëm Bundle ID-të e këtij aplikacioni.
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

import jwt

BUNDLE = 'com.besnikbegunca.megatools'
OLD = 'com.besnikbegunca.punetoria'
kid = os.environ['KID']
key = open(os.path.expanduser(f'~/private_keys/AuthKey_{kid}.p8')).read()


def stop(msg):
    print(f'::error::{msg}')
    sys.exit(1)


def get(path):
    now = int(time.time())
    token = jwt.encode({'iss': os.environ['ISS'], 'iat': now, 'exp': now + 600, 'aud': 'appstoreconnect-v1'},
                       key, algorithm='ES256', headers={'kid': kid})
    req = urllib.request.Request('https://api.appstoreconnect.apple.com/v1/' + path,
                                 headers={'Authorization': 'Bearer ' + token})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.load(r)['data']
    except urllib.error.HTTPError as e:
        codes = [x.get('code') for x in json.loads(e.read() or b'{}').get('errors', [])]
        if e.code == 401:
            stop('Apple nuk e pranon çelësin: kontrollo ASC_KEY_ID, ASC_ISSUER_ID dhe ASC_KEY_P8.')
        stop(f'Apple ktheu {e.code} {codes} për {path.split("?")[0]}: kontrollo rolin e çelësit ose marrëveshjet.')


def has(kind, field, bundle):
    return any(x['attributes'][field] == bundle for x in get(f'{kind}?filter[{field}]={bundle}&limit=200'))


registered = has('bundleIds', 'identifier', BUNDLE)
app = has('apps', 'bundleId', BUNDLE)
old_app = has('apps', 'bundleId', OLD)
print(f'Bundle ID {BUNDLE} i regjistruar: {registered}')
print(f'Aplikacion në App Store Connect me këtë ID: {app}')
print(f'Aplikacion me ID-në e vjetër {OLD}: {old_app}')
if not app:
    stop(f'Në App Store Connect nuk ka aplikacion me Bundle ID {BUNDLE}. Krijoje te Apps → + → New App.')
