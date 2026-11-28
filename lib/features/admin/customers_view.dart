import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../customer/order_tracking_view.dart' show callNumber;
import 'admin_ui.dart';
import 'web_skin.dart';

class _Customer {
  _Customer(this.key, this.name, this.phone);
  final String key;
  String name;
  String phone;
  final List<AppOrder> orders = [];
  double spent = 0;
  int get count => orders.where((o) => o.status != OrderStatus.cancelled).length;
  DateTime get last => orders.map((o) => o.createdAt).reduce((a, b) => a.isAfter(b) ? a : b);
  double get avg => count == 0 ? 0 : spent / count;

  String get tier => count >= 5 ? 'VIP' : (count >= 2 ? 'Regular' : 'New');
}

/// Customer list built from the restaurant's own order history.
class CustomersView extends StatefulWidget {
  const CustomersView({super.key, required this.orders, required this.loading, this.error});
  final List<AppOrder> orders;
  final bool loading;
  final Object? error;

  @override
  State<CustomersView> createState() => _CustomersViewState();
}

class _CustomersViewState extends State<CustomersView> {
  final _search = TextEditingController();
  String _q = '';
  String _sort = 'Top spenders';
  String _tier = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static Color tierColor(String t) => switch (t) {
        'VIP' => const Color(0xFFF59E0B),
        'Regular' => const Color(0xFF3B82F6),
        _ => const Color(0xFF16A34A),
      };

  @override
  Widget build(BuildContext context) {
    if (widget.error != null) return ErrorView(widget.error);
    if (widget.loading) return const Loading();
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);
    final pc = t.colorScheme.primary;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.6);

    final map = <String, _Customer>{};
    for (final o in widget.orders) {
      final key = o.userId.isNotEmpty ? o.userId : (o.userPhone.isNotEmpty ? o.userPhone : o.userName);
      if (key.isEmpty) continue;
      final c = map.putIfAbsent(key, () => _Customer(key, o.userName, o.userPhone));
      c.orders.add(o);
      if (c.name.isEmpty) c.name = o.userName;
      if (c.phone.isEmpty) c.phone = o.userPhone;
      if (o.status != OrderStatus.cancelled) c.spent += o.total;
    }
    final all = map.values.where((c) => c.orders.isNotEmpty).toList();
    final repeat = all.where((c) => c.count >= 2).length;
    final totalSpent = all.fold<double>(0, (s, c) => s + c.spent);
    final best = all.isEmpty ? null : (all.toList()..sort((a, b) => b.spent.compareTo(a.spent))).first;

    var list = all.where((c) {
      final q = _q;
      final okQ = q.isEmpty || c.name.toLowerCase().contains(q) || c.phone.toLowerCase().contains(q);
      final okT = _tier == 'All' || c.tier == _tier;
      return okQ && okT;
    }).toList();
    list.sort(switch (_sort) {
      'Most orders' => (a, b) => b.count.compareTo(a.count),
      'Most recent' => (a, b) => b.last.compareTo(a.last),
      _ => (a, b) => b.spent.compareTo(a.spent),
    });

    final kpis = [
      KpiCard(icon: Icons.groups_rounded, label: 'Customers', value: '${all.length}', color: pc, hint: 'Ordered at least once', watermark: Icons.groups_rounded),
      KpiCard(
        icon: Icons.favorite_rounded,
        label: 'Repeat customers',
        value: all.isEmpty ? '0%' : '${(repeat / all.length * 100).toStringAsFixed(0)}%',
        color: const Color(0xFFE5484D),
        hint: '$repeat ordered 2+ times',
        watermark: Icons.favorite_rounded,
      ),
      KpiCard(
        icon: Icons.account_balance_wallet_rounded,
        label: 'Avg. lifetime value',
        value: r.money(all.isEmpty ? 0 : totalSpent / all.length),
        color: const Color(0xFF16A34A),
        hint: 'Per customer',
        watermark: Icons.account_balance_wallet_rounded,
      ),
      KpiCard(
        icon: Icons.emoji_events_rounded,
        label: 'Top customer',
        value: best == null ? '-' : (best.name.isEmpty ? 'Guest' : best.name.split(' ').first),
        color: const Color(0xFFF59E0B),
        hint: best == null ? 'No orders yet' : '${r.money(best.spent)} spent',
        watermark: Icons.emoji_events_rounded,
      ),
    ];

    final cols = wide ? 4 : (width >= 600 ? 2 : 1);

    return MaxWidth(
      width: 1240,
      child: ListView(
        padding: EdgeInsets.all(wide ? 28 : 16),
        children: [
          PageHeader(
            title: 'Customers',
            subtitle: 'Know who orders from you, how often, and who your best customers are.',
          ),
          LayoutBuilder(builder: (context, c) {
            const gap = 16.0;
            final w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(spacing: gap, runSpacing: gap, children: [for (final k in kpis) SizedBox(width: w, child: k)]);
          }),
          const SizedBox(height: 20),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (final f in const ['All', 'VIP', 'Regular', 'New'])
              ChoiceChip(label: Text(f == 'All' ? 'All customers' : f), selected: _tier == f, showCheckmark: false, onSelected: (_) => setState(() => _tier = f)),
            const SizedBox(width: 8),
            for (final s in const ['Top spenders', 'Most orders', 'Most recent'])
              ChoiceChip(
                avatar: const Icon(Icons.sort_rounded, size: 16),
                label: Text(s),
                selected: _sort == s,
                showCheckmark: false,
                onSelected: (_) => setState(() => _sort = s),
              ),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _search,
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search by name or phone',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _q.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() {
                        _search.clear();
                        _q = '';
                      }),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          if (all.isEmpty)
            const SizedBox(height: 320, child: EmptyView(icon: Icons.groups_outlined, title: 'No customers yet', message: 'Customers appear here after their first order.'))
          else if (list.isEmpty)
            const SizedBox(height: 240, child: EmptyView(icon: Icons.search_off_rounded, title: 'No customer matches'))
          else
            Container(
              decoration: softCard(context, radius: 24),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                if (wide)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                    color: pc.withValues(alpha: 0.06),
                    child: Row(children: [
                      const SizedBox(width: 56),
                      Expanded(flex: 4, child: Text('Customer', style: _head(t))),
                      Expanded(flex: 2, child: Text('Orders', style: _head(t))),
                      Expanded(flex: 2, child: Text('Total spent', style: _head(t))),
                      Expanded(flex: 2, child: Text('Avg. order', style: _head(t))),
                      Expanded(flex: 2, child: Text('Last order', style: _head(t))),
                      const SizedBox(width: 90),
                    ]),
                  ),
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0 || wide) Divider(color: t.colorScheme.outlineVariant.withValues(alpha: 0.6)),
                  InkWell(
                    onTap: () => _open(context, r, list[i]),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: wide ? 22 : 16, vertical: 14),
                      child: wide ? _wideRow(context, r, list[i], muted) : _narrowRow(context, r, list[i], muted),
                    ),
                  ),
                ],
              ]),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  TextStyle? _head(ThemeData t) => t.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800, color: t.colorScheme.onSurface.withValues(alpha: 0.6));

  Widget _avatar(BuildContext context, _Customer c) {
    final color = tierColor(c.tier);
    return CircleAvatar(
      radius: 22,
      backgroundColor: color.withValues(alpha: 0.16),
      child: Text(c.name.isEmpty ? '?' : c.name.characters.first.toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.w800)),
    );
  }

  Widget _tierChip(_Customer c) {
    final color = tierColor(c.tier);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
      child: Text(c.tier, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11)),
    );
  }

  Widget _wideRow(BuildContext context, Restaurant r, _Customer c, Color muted) => Row(children: [
        _avatar(context, c),
        const SizedBox(width: 12),
        Expanded(
          flex: 4,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(c.name.isEmpty ? 'Guest' : c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800))),
              const SizedBox(width: 8),
              _tierChip(c),
            ]),
            Text(c.phone.isEmpty ? 'No phone' : c.phone, style: TextStyle(color: muted, fontSize: 12.5)),
          ]),
        ),
        Expanded(flex: 2, child: Text('${c.count}', style: const TextStyle(fontWeight: FontWeight.w700))),
        Expanded(flex: 2, child: Text(r.money(c.spent), style: const TextStyle(fontWeight: FontWeight.w800))),
        Expanded(flex: 2, child: Text(r.money(c.avg))),
        Expanded(flex: 2, child: Text(DateFormat('d MMM yyyy').format(c.last), style: TextStyle(color: muted))),
        SizedBox(
          width: 90,
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (c.phone.isNotEmpty) IconButton(tooltip: 'Call', onPressed: () => callNumber(context, c.phone), icon: const Icon(Icons.call_rounded, size: 20)),
            const Icon(Icons.chevron_right_rounded),
          ]),
        ),
      ]);

  Widget _narrowRow(BuildContext context, Restaurant r, _Customer c, Color muted) => Row(children: [
        _avatar(context, c),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(c.name.isEmpty ? 'Guest' : c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800))),
              const SizedBox(width: 8),
              _tierChip(c),
            ]),
            Text('${c.count} orders - last ${DateFormat('d MMM').format(c.last)}', style: TextStyle(color: muted, fontSize: 12.5)),
          ]),
        ),
        Text(r.money(c.spent), style: const TextStyle(fontWeight: FontWeight.w800)),
      ]);

  void _open(BuildContext context, Restaurant r, _Customer c) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(c.name.isEmpty ? 'Guest' : c.name),
        content: SizedBox(
          width: 460,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${c.phone.isEmpty ? 'No phone' : c.phone}  -  ${c.count} orders  -  ${r.money(c.spent)} spent'),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                child: Column(children: [
                  for (final o in (c.orders.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))).take(12))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${o.shortId}  -  ${r.money(o.total)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${DateFormat('d MMM, h:mm a').format(o.createdAt)}  -  ${o.lines.map((l) => '${l.qty}x ${l.name}').join(', ')}', maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: StatusPill(o.status),
                    ),
                ]),
              ),
            ),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}
