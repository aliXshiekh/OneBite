"""Checks the promo-code security rules against the LOCAL emulator.

  python tools/demo/test_promo_rules.py
"""
import json
import os
import urllib.error
import urllib.request

PROJECT = 'returant-app-008'
HOST = os.environ.get('EMU_HOST', '127.0.0.1')
AUTH = f'http://{HOST}:9199/identitytoolkit.googleapis.com/v1'
BASE = f'http://{HOST}:8085/v1/projects/{PROJECT}/databases/(default)/documents'
DB = f'projects/{PROJECT}/databases/(default)'
PW = 'Demo@1234'


def call(url, body=None, token=None, method=None):
    req = urllib.request.Request(url, data=json.dumps(body).encode() if body is not None else None, method=method or ('POST' if body is not None else 'GET'))
    req.add_header('Content-Type', 'application/json')
    if token:
        req.add_header('Authorization', 'Bearer ' + token)
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status, json.loads(r.read() or b'{}')
    except urllib.error.HTTPError as e:
        return e.code, {}


def login(email):
    _, r = call(f'{AUTH}/accounts:signInWithPassword?key=x', {'email': email, 'password': PW, 'returnSecureToken': True})
    return r['idToken']


def fields(d):
    out = {}
    for k, v in d.items():
        out[k] = {'booleanValue': v} if isinstance(v, bool) else {'integerValue': str(v)} if isinstance(v, int) else {'doubleValue': v} if isinstance(v, float) else {'stringValue': v}
    return out


def commit(token, writes):
    return call(f'{BASE}:commit', {'writes': writes}, token)[0]


def doc(path): return f'{DB}/documents/{path}'


def main():
    owner = login('owner.burgerlab@demo.niwala.test')
    cust = login('customer@niwala.test')
    path = 'restaurants/rest1/promos/RULETEST'
    ok = True

    def check(name, got, want):
        nonlocal ok
        good = got == want
        ok &= good
        print(('PASS' if good else 'FAIL'), name, got)

    # owner creates a code limited to 2 uses
    check('owner can create', commit(owner, [{'update': {'name': doc(path), 'fields': fields({'isActive': True, 'usageLimit': 2, 'usedCount': 0, 'value': 10.0, 'type': 'percent'})}}]), 200)
    check('customer can read one code', call(f'{BASE}/{path}', token=cust)[0], 200)
    check('customer cannot list codes', call(f'{BASE}/restaurants/rest1/promos', token=cust)[0], 403)
    check('customer cannot edit the value', commit(cust, [{'update': {'name': doc(path), 'fields': fields({'value': 99.0})}, 'updateMask': {'fieldPaths': ['value']}}]), 403)
    check('customer cannot reset the counter', commit(cust, [{'update': {'name': doc(path), 'fields': fields({'usedCount': 0})}, 'updateMask': {'fieldPaths': ['usedCount']}}]), 403)
    check('customer cannot jump the counter by 2', commit(cust, [{'update': {'name': doc(path), 'fields': fields({'usedCount': 2})}, 'updateMask': {'fieldPaths': ['usedCount']}}]), 403)
    check('customer can redeem once (+1)', commit(cust, [{'update': {'name': doc(path), 'fields': fields({'usedCount': 1})}, 'updateMask': {'fieldPaths': ['usedCount']}}]), 200)
    check('customer can redeem twice (+1)', commit(cust, [{'update': {'name': doc(path), 'fields': fields({'usedCount': 2})}, 'updateMask': {'fieldPaths': ['usedCount']}}]), 200)
    check('limit reached: third redemption blocked', commit(cust, [{'update': {'name': doc(path), 'fields': fields({'usedCount': 3})}, 'updateMask': {'fieldPaths': ['usedCount']}}]), 403)
    check('customer cannot delete', call(f'{BASE}/{path}', token=cust, method='DELETE')[0], 403)
    check('owner can delete', call(f'{BASE}/{path}', token=owner, method='DELETE')[0], 200)
    print('ALL PASS' if ok else 'SOME FAILED')
    raise SystemExit(0 if ok else 1)


main()
