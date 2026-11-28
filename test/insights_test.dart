import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onebite/data/models/order.dart';
import 'package:onebite/features/admin/charts.dart';
import 'package:onebite/features/admin/csv_export.dart';

AppOrder _order(String id, double total, {String name = 'Ali, "AJ" Raza'}) => AppOrder(
      id: id,
      userId: 'u1',
      userName: name,
      userPhone: '0300',
      address: 'Street 1',
      lines: const [CartLine(itemId: 'a', name: 'Burger', price: 500, qty: 2)],
      subtotal: total,
      discount: 0,
      tax: 0,
      deliveryFee: 0,
      total: total,
      status: OrderStatus.delivered,
      createdAt: DateTime(2026, 11, 17, 20, 30),
    );

void main() {
  test('ordersToCsv escapes commas and quotes', () {
    final csv = ordersToCsv([_order('abcdef123', 1000)]);
    final lines = csv.split('\n');
    expect(lines.first, startsWith('Order,Date,Customer'));
    expect(lines[1], contains('"Ali, ""AJ"" Raza"'));
    expect(lines[1], contains('2 x Burger'));
  });

  test('BarChartPro.niceMax rounds up to a friendly axis maximum', () {
    expect(BarChartPro.niceMax(0), 4);
    expect(BarChartPro.niceMax(37), greaterThanOrEqualTo(37));
    expect(BarChartPro.niceMax(26000), greaterThanOrEqualTo(26000));
    expect(BarChartPro.niceMax(26000) / 4, closeTo(BarChartPro.niceMax(26000) / 4, 0.001));
  });

  testWidgets('charts lay out without overflow on a phone width', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(padding: const EdgeInsets.all(16), children: [
          BarChartPro(
            values: List.generate(30, (i) => (i * 37 % 11) * 1000.0),
            labels: List.generate(30, (i) => '${i + 1} Nov'),
            color: Colors.red,
            format: (v) => v.toStringAsFixed(0),
            labelEvery: 6,
          ),
          const RankList(color: Colors.red, items: [RankItem('Crown Crust Pizza', 16390, 'Rs 16,390', sub: '11 sold')]),
          const Highlight(icon: Icons.schedule, title: 'Busiest hour', text: '8 PM - 9 PM', color: Colors.orange),
          RangeSwitch(days: 30, onChanged: (_) {}),
        ]),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('Busiest hour'), findsOneWidget);
  });
}
