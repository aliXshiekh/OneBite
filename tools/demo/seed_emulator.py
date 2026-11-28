"""Seeds the LOCAL Firebase emulators (never the live project) with the demo
restaurants so the app can be tested end to end.

  firebase emulators:start --only auth,firestore --project returant-app-008
  python tools/demo/seed_emulator.py
"""
import json, os, urllib.request, urllib.error

PROJECT = 'returant-app-008'
HOST = os.environ.get('EMU_HOST', '127.0.0.1')
AUTH = f'http://{HOST}:9199/identitytoolkit.googleapis.com/v1'
FS = f'http://{HOST}:8085/v1/projects/{PROJECT}/databases/(default)/documents'
DB = f'projects/{PROJECT}/databases/(default)/documents'
PW = 'Demo@1234'
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))


def call(url, body=None, token=None):
    req = urllib.request.Request(url, data=json.dumps(body).encode() if body is not None else None,
                                 method='POST' if body is not None else 'GET')
    req.add_header('Content-Type', 'application/json')
    if token:
        req.add_header('Authorization', 'Bearer ' + token)
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return json.loads(r.read() or b'{}')
    except urllib.error.HTTPError as e:
        raise SystemExit(f'HTTP {e.code} {url}\n{e.read().decode()[:500]}')


def enc(v):
    if isinstance(v, bool): return {'booleanValue': v}
    if isinstance(v, int): return {'integerValue': str(v)}
    if isinstance(v, float): return {'doubleValue': v}
    if isinstance(v, str): return {'stringValue': v}
    raise TypeError(v)


def w(path, fields):
    return {'update': {'name': f'{DB}/{path}', 'fields': {k: enc(x) for k, x in fields.items()}}}


def commit(token, writes):
    for i in range(0, len(writes), 400):
        call(f'{FS}:commit', {'writes': writes[i:i + 400]}, token)


def signup(email, pw=PW):
    r = call(f'{AUTH}/accounts:signUp?key=x', {'email': email, 'password': pw, 'returnSecureToken': True})
    return r['localId'], r['idToken']


def main():
    data = json.load(open(os.path.join(ROOT, 'assets', 'demo', 'demo.json'), encoding='utf8'))
    ouid, otok = signup('platform@niwala.test')
    commit(otok, [w('platform/config', {'ownerUid': ouid}), w(f'platformAdmins/{ouid}', {'email': 'platform@niwala.test'})])
    # (re-login so the new platformAdmins doc is honoured)
    r = call(f'{AUTH}/accounts:signInWithPassword?key=x', {'email': 'platform@niwala.test', 'password': PW, 'returnSecureToken': True})
    otok = r['idToken']
    for n, rs in enumerate(data):
        uid, _ = signup(rs['owner'])
        rid = f'rest{n + 1}'
        ws = [w(f'restaurants/{rid}', {
            'name': rs['name'], 'code': rs['code'], 'tagline': rs['tagline'], 'logoUrl': rs['logoUrl'],
            'bannerUrl': rs['bannerUrl'], 'primaryColor': rs['primary'], 'secondaryColor': rs['secondary'],
            'currency': 'Rs', 'phone': rs['phone'], 'address': rs['address'], 'deliveryFee': float(rs['delivery']),
            'freeDeliveryAbove': float(rs['free_above']), 'discountPercent': float(rs['discount']),
            'taxPercent': 0.0, 'minOrder': 0.0, 'isOpen': True, 'isActive': True, 'ownerUid': uid}),
            w(f'restaurantCodes/{rs["code"]}', {'restaurantId': rid}),
            w(f'users/{uid}', {'name': rs['name'] + ' Owner', 'email': rs['owner'], 'role': 'admin', 'restaurantId': rid})]
        for ci, c in enumerate(rs['cats']):
            cid = f'c{ci}'
            ws.append(w(f'restaurants/{rid}/categories/{cid}', {'name': c['name'], 'imageUrl': c['imageUrl'], 'sort': ci, 'isActive': True}))
            for ii, i in enumerate(c['items']):
                ws.append(w(f'restaurants/{rid}/items/{cid}i{ii}', {
                    'categoryId': cid, 'name': i['name'], 'description': i['description'], 'price': float(i['price']),
                    'oldPrice': float(i['oldPrice']), 'imageUrl': i['imageUrl'], 'prepTime': i['prepTime'],
                    'isAvailable': True, 'isFeatured': bool(i['featured'])}))
        commit(otok, ws)
        print('seeded', rs['name'], rs['code'], len(ws), 'docs')
    cuid, ctok = signup('customer@niwala.test')
    commit(ctok, [w(f'users/{cuid}', {'name': 'Test Customer', 'email': 'customer@niwala.test', 'phone': '+923000000000', 'role': 'customer'})])
    print('customer@niwala.test /', PW)


main()
