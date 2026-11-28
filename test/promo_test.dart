import 'package:flutter_test/flutter_test.dart';
import 'package:onebite/core/tenant/restaurant.dart';
import 'package:onebite/data/models/menu.dart';
import 'package:onebite/data/models/promo.dart';

void main() {
  final r = Restaurant.fromMap('r1', {
    'name': 'Test',
    'code': 'TEST',
    'currency': 'Rs',
    'deliveryFee': 100.0,
    'freeDeliveryAbove': 5000.0,
    'discountPercent': 10.0,
    'taxPercent': 5.0,
    'minOrder': 0.0,
  });
  String money(num v) => r.money(v);

  test('percent promo is capped and never exceeds the cart', () {
    const p = Promo(code: 'SAVE20', value: 20, maxDiscount: 150);
    expect(p.discountFor(500), 100);
    expect(p.discountFor(2000), 150);
    expect(const Promo(code: 'BIG', isPercent: false, value: 900).discountFor(400), 400);
  });

  test('promo problems are reported in plain words', () {
    expect(const Promo(code: 'A', isActive: false).problem(1000, money), contains('not active'));
    expect(Promo(code: 'A', expiresAt: DateTime(2020)).problem(1000, money), contains('expired'));
    expect(const Promo(code: 'A', usageLimit: 5, usedCount: 5).problem(1000, money), contains('redeemed'));
    expect(const Promo(code: 'A', minOrder: 1500).problem(1000, money), contains('500'));
    expect(const Promo(code: 'A', minOrder: 500).problem(1000, money), isNull);
  });

  test('pricing applies the promo after the restaurant discount and before tax', () {
    const promo = Promo(code: 'SAVE10', value: 10);
    final p = r.pricing(1000, promo: promo);
    // 1000 - 10% = 900; promo 10% of 900 = 90; base 810; tax 5% = 40.5; delivery 100
    expect(p.discount, 100);
    expect(p.promoDiscount, closeTo(90, 0.001));
    expect(p.tax, closeTo(40.5, 0.001));
    expect(p.total, closeTo(950.5, 0.001));
    expect(p.promoCode, 'SAVE10');
  });

  test('a promo below its minimum order changes nothing', () {
    const promo = Promo(code: 'BIGSPEND', value: 50, minOrder: 3000);
    final p = r.pricing(1000, promo: promo);
    expect(p.promoDiscount, 0);
    expect(p.promoCode, '');
    expect(p.total, closeTo(r.pricing(1000).total, 0.001));
  });

  test('temporary sold-out hides an item until it expires', () {
    final out = MenuItem(id: 'i', categoryId: 'c', name: 'Burger', price: 100, soldOutUntil: DateTime.now().add(const Duration(hours: 2)));
    expect(out.isAvailable, isFalse);
    expect(out.availableFlag, isTrue);
    final back = MenuItem(id: 'i', categoryId: 'c', name: 'Burger', price: 100, soldOutUntil: DateTime.now().subtract(const Duration(minutes: 1)));
    expect(back.isAvailable, isTrue);
    expect(MenuItem(id: 'i', categoryId: 'c', name: 'x', price: 1, isAvailable: false).isAvailable, isFalse);
  });
}
