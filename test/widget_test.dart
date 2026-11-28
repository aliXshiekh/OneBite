import 'package:flutter_test/flutter_test.dart';
import 'package:onebite/core/state/tenant_controller.dart';
import 'package:onebite/core/tenant/restaurant.dart';

void main() {
  const r = Restaurant(
    id: 'r1',
    name: 'Test Kitchen',
    code: 'TEST1',
    deliveryFee: 100,
    freeDeliveryAbove: 1500,
    discountPercent: 10,
    taxPercent: 5,
  );

  group('Restaurant pricing', () {
    test('applies discount, tax and delivery fee', () {
      final p = r.pricing(1000);
      expect(p.discount, 100);
      expect(p.tax, closeTo(45, 0.001));
      expect(p.delivery, 100);
      expect(p.total, closeTo(1045, 0.001));
    });

    test('delivery is free above the threshold', () {
      final p = r.pricing(2000);
      expect(p.delivery, 0);
      expect(p.total, closeTo(1800 * 1.05, 0.001));
    });

    test('formats money with the restaurant currency', () {
      expect(r.money(250), 'Rs 250');
      expect(r.money(99.5), 'Rs 99.50');
    });
  });

  group('Restaurant code parsing', () {
    test('accepts plain codes, deep links and urls', () {
      expect(TenantController.parseCode(' kfc-101 '), 'KFC101');
      expect(TenantController.parseCode('onebite://r/KFC101'), 'KFC101');
      expect(TenantController.parseCode('https://onebite.app/r/cheese5'), 'CHEESE5');
    });
  });
}
