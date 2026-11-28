import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onebite/features/admin/admin_ui.dart';
import 'package:onebite/features/auth/login_view.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  for (final size in const [Size(1440, 900), Size(1024, 700), Size(390, 800)]) {
    testWidgets('admin building blocks lay out without overflow at ${size.width.toInt()}px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_host(ListView(children: [
        const PageHeader(title: 'Orders', subtitle: 'A fairly long subtitle that explains the page to the owner.', actions: [
          FilledButton(onPressed: null, child: Text('Save changes')),
        ]),
        const KpiCard(icon: Icons.payments_rounded, label: 'Revenue today', value: 'Rs 123,456', color: Colors.green, hint: 'Last 7 days Rs 999,999'),
      ])));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sidebar renders items, badge and user block', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var picked = -1;
    await tester.pumpWidget(_host(Row(children: [
      AdminSidebar(
        brandName: 'Burger Lab with a very long restaurant name',
        brandLogoUrl: '',
        brandColor: Colors.orange,
        entries: const [
          NavEntry(Icons.home_outlined, Icons.home, 'Home'),
          NavEntry(Icons.receipt_long_outlined, Icons.receipt_long, 'Orders', badge: 3),
        ],
        selected: 0,
        onSelect: (i) => picked = i,
        userName: 'Ahmed',
        userRole: 'Restaurant owner',
        onSignOut: () {},
      ),
      const Expanded(child: SizedBox()),
    ])));
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Orders'));
    expect(picked, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('staff hero fits a laptop screen', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(const SizedBox(width: 700, height: 720, child: StaffHero())));
    expect(tester.takeException(), isNull);
    expect(find.text('Real-time orders'), findsOneWidget);
  });
}
