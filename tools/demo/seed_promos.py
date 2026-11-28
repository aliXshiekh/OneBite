"""Adds a few sample promo codes (and one sold-out item) to the LOCAL emulator.

  python tools/demo/seed_promos.py
"""
import datetime as dt
import json
import os
import urllib.request

PROJECT = 'returant-app-008'
HOST = os.environ.get('EMU_HOST', '127.0.0.1')
BASE = f'http://{HOST}:8085/v1/projects/{PROJECT}/databases/(default)/documents'
DB = f'projects/{PROJECT}/databases/(default)/documents'


def s(v): return {'stringValue': v}
def d(v): return {'doubleValue': float(v)}
def i(v): return {'integerValue': str(v)}
def b(v): return {'booleanValue': v}
def t(v): return {'timestampValue': v.astimezone(dt.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')}


def promo(code, typ, value, **kw):
    f = {'type': s(typ), 'value': d(value), 'description': s(kw.get('desc', '')), 'minOrder': d(kw.get('min', 0)),
         'maxDiscount': d(kw.get('cap', 0)), 'usageLimit': i(kw.get('limit', 0)), 'usedCount': i(kw.get('used', 0)),
         'isActive': b(kw.get('active', True)), 'createdAt': t(dt.datetime.now() - dt.timedelta(days=kw.get('age', 3)))}
    if 'ends' in kw:
        f['expiresAt'] = t(kw['ends'])
    return {'update': {'name': f'{DB}/restaurants/rest1/promos/{code}', 'fields': f}}


now = dt.datetime.now()
writes = [
    promo('WELCOME10', 'percent', 10, desc='Welcome offer for new customers', used=42, age=20),
    promo('FEAST200', 'fixed', 200, desc='Rs 200 off big orders', min=1500, limit=100, used=64, ends=now + dt.timedelta(days=21), age=9),
    promo('WEEKEND25', 'percent', 25, desc='Weekend special', min=1000, cap=400, limit=50, used=50, age=15),
    promo('SUMMER15', 'percent', 15, desc='Summer sale', ends=now - dt.timedelta(days=4), used=18, age=40),
    promo('FRIENDS5', 'percent', 5, desc='Refer a friend', active=False, used=3, age=6),
]
req = urllib.request.Request(f'{BASE}:commit', data=json.dumps({'writes': writes}).encode(), method='POST')
req.add_header('Content-Type', 'application/json')
req.add_header('Authorization', 'Bearer owner')
urllib.request.urlopen(req, timeout=30).read()

# a couple of items sold out (one temporarily) so the Stock screen has something to show
items = json.loads(urllib.request.urlopen(urllib.request.Request(f'{BASE}/restaurants/rest1/items?pageSize=40', headers={'Authorization': 'Bearer owner'})).read())['documents']
for n, doc in enumerate(items[:3]):
    fields = {'isAvailable': b(n != 0)}
    mask = ['isAvailable']
    if n == 1:
        fields['soldOutUntil'] = t(now + dt.timedelta(hours=26))
        mask.append('soldOutUntil')
    body = {'writes': [{'update': {'name': doc['name'], 'fields': fields}, 'updateMask': {'fieldPaths': mask}}]}
    r = urllib.request.Request(f'{BASE}:commit', data=json.dumps(body).encode(), method='POST')
    r.add_header('Content-Type', 'application/json')
    r.add_header('Authorization', 'Bearer owner')
    urllib.request.urlopen(r, timeout=30).read()
print('seeded promos and stock')
