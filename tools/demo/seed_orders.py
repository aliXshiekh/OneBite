"""Adds realistic order history to the LOCAL emulator so analytics screens have data.

  python tools/demo/seed_emulator.py     # first
  python tools/demo/seed_orders.py
"""
import datetime as dt
import json
import os
import random
import urllib.request

PROJECT = 'returant-app-008'
HOST = os.environ.get('EMU_HOST', '127.0.0.1')
FS = f'http://{HOST}:8085/v1/projects/{PROJECT}/databases/(default)/documents'
DB = f'projects/{PROJECT}/databases/(default)/documents'
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
random.seed(7)

NAMES = ['Ali Raza', 'Sara Khan', 'Ahmed Malik', 'Hina Tariq', 'Bilal Shah', 'Zoya Ahmed', 'Usman Ali', 'Mariam Noor',
         'Hamza Iqbal', 'Ayesha Siddiqui', 'Fahad Mir', 'Noor Fatima', 'Danish Butt', 'Iqra Javed', 'Saad Qureshi',
         'Laiba Aslam', 'Taha Hussain', 'Rida Naseem', 'Omar Farooq', 'Mehak Rauf']
HOURS = [12, 13, 13, 14, 19, 20, 20, 21, 21, 22, 18, 15, 23, 11]
WEEKDAY = [1, 1, 1, 2, 3, 3, 2]  # weights Mon..Sun


def ts(d):
    return {'timestampValue': d.astimezone(dt.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')}


def s(v): return {'stringValue': v}
def n(v): return {'doubleValue': float(v)}


def line(i, q):
    return {'mapValue': {'fields': {'itemId': s('x'), 'name': s(i['name']), 'price': n(i['price']), 'qty': {'integerValue': str(q)}, 'imageUrl': s('')}}}


def main():
    data = json.load(open(os.path.join(ROOT, 'assets', 'demo', 'demo.json'), encoding='utf8'))
    volumes = [170, 95, 45]
    now = dt.datetime.now()
    writes = []
    for idx, rs in enumerate(data):
        items = [i for c in rs['cats'] for i in c['items']]
        rid = f'rest{idx + 1}'
        for k in range(volumes[idx % 3]):
            while True:
                day = now - dt.timedelta(days=random.randint(0, 59))
                if random.random() < WEEKDAY[day.weekday()] / 3: break
            when = day.replace(hour=random.choice(HOURS), minute=random.randint(0, 59), second=random.randint(0, 59))
            if when > now: when = now - dt.timedelta(minutes=random.randint(5, 240))
            who = NAMES[min(int(random.expovariate(0.28)), len(NAMES) - 1)]
            chosen = random.sample(items, random.randint(1, 3))
            qtys = [random.randint(1, 3) for _ in chosen]
            sub = sum(i['price'] * q for i, q in zip(chosen, qtys))
            fee = float(rs['delivery']) if sub < float(rs['free_above']) else 0.0
            disc = sub * float(rs['discount']) / 100
            total = sub - disc + fee
            age = (now - when).total_seconds()
            r = random.random()
            status = 'cancelled' if r < 0.07 else 'delivered'
            if age < 3600 * 2: status = random.choice(['placed', 'preparing', 'outForDelivery', 'delivered'])
            fields = {
                'userId': s('cust' + str(NAMES.index(who))), 'userName': s(who), 'userPhone': s('03%09d' % (100000000 + NAMES.index(who) * 7919)),
                'address': s('House %d, Street %d, Lahore' % (random.randint(1, 90), random.randint(1, 20))),
                'lines': {'arrayValue': {'values': [line(i, q) for i, q in zip(chosen, qtys)]}},
                'subtotal': n(sub), 'discount': n(disc), 'tax': n(0), 'deliveryFee': n(fee), 'total': n(total),
                'status': s(status), 'createdAt': ts(when), 'paymentMethod': s(random.choice(['Cash on delivery', 'Cash on delivery', 'Card on delivery'])),
                'note': s(''), 'riderId': s(''), 'riderName': s(''), 'riderPhone': s(''),
            }
            writes.append({'update': {'name': f'{DB}/restaurants/{rid}/orders/seed{idx}x{k:04d}', 'fields': fields}})
    for i in range(0, len(writes), 300):
        req = urllib.request.Request(f'{FS}:commit', data=json.dumps({'writes': writes[i:i + 300]}).encode(), method='POST')
        req.add_header('Content-Type', 'application/json')
        req.add_header('Authorization', 'Bearer owner')
        urllib.request.urlopen(req, timeout=60).read()
    print('seeded', len(writes), 'orders')


main()
