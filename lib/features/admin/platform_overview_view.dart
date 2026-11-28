import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/repos/misc_repos.dart';
import '../../data/repos/order_repo.dart';
import 'admin_ui.dart';
import 'admin_widgets.dart';
import 'charts.dart';
import 'csv_export.dart';

/// Platform owner home: network-wide sales, restaurant leaderboard and alerts.
class PlatformOverview extends StatefulWidget {
  const PlatformOverview({super.key});

  @override
  State<PlatformOverview> createState() => _PlatformOverviewState();
}

class _PlatformOverviewState extends State<PlatformOverview> {
  final _repo = RestaurantRepo();
  late final Stream<List<Restaurant>> _restaurants = _repo.watchAll();
  final Map<String, List<AppOrder>> _orders = {};
  final Map<String, StreamSubscription<List<AppOrder>>> _subs = {};
  int _days = 30;

  void _sync(List<Restaurant> list) {
    final ids = {for (final r in list) r.id};
    for (final r in list) {
      if (_subs.containsKey(r.id)) continue;
      _subs[r.id] = OrderRepo.watchOf(r.id, limit: 600).listen(
        (o) {
          if (mounted) setState(() => _orders[r.id] = o);
        },
        onError: (_) {
          if (mounted) setState(() => _orders[r.id] = const []);
        },
      );
    }
    for (final id in _subs.keys.toList()) {
      if (!ids.contains(id)) {
        _subs.remove(id)?.cancel();
        _orders.remove(id);
      }
    }
  }

  @override
  void dispose() {
    for (final s in _subs.values) {
      s.cancel();
    }
    super.dispose();
  }

  static bool _valid(AppOrder o) => o.status != OrderStatus.cancelled;

  static String _delta(double cur, double prev) {
    if (prev == 0) return cur == 0 ? 'No change' : 'New activity';
    final p = (cur - prev) / prev * 100;
    return '${p >= 0 ? '▲' : '▼'} ${p.abs().toStringAsFixed(0)}% vs prev.';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Restaurant>>(
      stream: _restaurants,
      builder: (context, snap) {
        if (snap.hasError) return ErrorView(snap.error);
        if (!snap.hasData) return const Loading();
        final list = snap.data!;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _sync(list);
        });
        if (list.isEmpty) {
          return const EmptyView(icon: Icons.insights_rounded, title: 'No restaurants yet', message: 'Add your first restaurant to see platform analytics here.');
        }
        if (list.any((r) => !_orders.containsKey(r.id))) return const Loading();
        return _body(context, list);
      },
    );
  }

  Widget _body(BuildContext context, List<Restaurant> list) {
    final t = Theme.of(context);
    final pc = t.colorScheme.primary;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 980;
    final money = list.first.money;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: _days - 1));
    final prevStart = start.subtract(Duration(days: _days));

    final perRestaurant = <Restaurant, List<AppOrder>>{};
    final prevAll = <AppOrder>[];
    final curAll = <AppOrder>[];
    for (final r in list) {
      final o = _orders[r.id] ?? const <AppOrder>[];
      final cur = o.where((x) => !x.createdAt.isBefore(start)).toList();
      perRestaurant[r] = cur;
      curAll.addAll(cur);
      prevAll.addAll(o.where((x) => !x.createdAt.isBefore(prevStart) && x.createdAt.isBefore(start)));
    }
    final curValid = curAll.where(_valid).toList();
    final prevValid = prevAll.where(_valid).toList();
    double sum(Iterable<AppOrder> l) => l.fold(0.0, (s, o) => s + o.total);
    final gmv = sum(curValid);
    final prevGmv = sum(prevValid);
    final avg = curValid.isEmpty ? 0.0 : gmv / curValid.length;

    final perDay = List<double>.filled(_days, 0);
    for (final o in curValid) {
      final i = DateTime(o.createdAt.year, o.createdAt.month, o.createdAt.day).difference(start).inDays;
      if (i >= 0 && i < _days) perDay[i] += o.total;
    }
    final labels = [for (var i = 0; i < _days; i++) DateFormat(_days <= 7 ? 'E' : 'd MMM').format(start.add(Duration(days: i)))];

    final ranked = perRestaurant.entries.map((e) {
      final v = e.value.where(_valid).toList();
      return (r: e.key, revenue: sum(v), orders: v.length);
    }).toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    final recent = (curAll.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))).take(8).toList();
    // Which restaurant an order belongs to (orders carry no restaurant id).
    final owner = <AppOrder, Restaurant>{};
    perRestaurant.forEach((r, os) {
      for (final o in os) {
        owner[o] = r;
      }
    });

    final active7 = <String>{};
    for (final r in list) {
      final week = (_orders[r.id] ?? const <AppOrder>[]).where((o) => !o.createdAt.isBefore(today.subtract(const Duration(days: 6))));
      if (week.isNotEmpty) active7.add(r.id);
    }
    final attention = <({Restaurant r, String why, IconData icon, Color color})>[
      for (final r in list)
        if (!r.isActive)
          (r: r, why: 'Disabled - customers cannot order', icon: Icons.block_rounded, color: const Color(0xFFE5484D))
        else if (!r.isOpen)
          (r: r, why: 'Currently closed', icon: Icons.nightlight_round, color: const Color(0xFFD97706))
        else if (!active7.contains(r.id))
          (r: r, why: 'No orders in the last 7 days', icon: Icons.hourglass_empty_rounded, color: const Color(0xFF3B82F6)),
    ];

    final kpis = [
      KpiCard(icon: Icons.account_balance_wallet_rounded, label: 'Platform sales', value: money(gmv), color: pc, hint: _delta(gmv, prevGmv), spark: perDay),
      KpiCard(icon: Icons.receipt_long_rounded, label: 'Orders', value: '${curValid.length}', color: const Color(0xFF3B82F6), hint: _delta(curValid.length.toDouble(), prevValid.length.toDouble()), watermark: Icons.receipt_long_rounded),
      KpiCard(icon: Icons.storefront_rounded, label: 'Live restaurants', value: '${list.where((r) => r.isActive && r.isOpen).length}/${list.length}', color: const Color(0xFF16A34A), hint: '${active7.length} with orders this week', watermark: Icons.storefront_rounded),
      KpiCard(icon: Icons.shopping_basket_rounded, label: 'Average order', value: money(avg), color: const Color(0xFF8B5CF6), hint: 'Across all restaurants', watermark: Icons.shopping_basket_rounded),
    ];

    final chart = AdminCard(
      title: 'Sales across the platform',
      subtitle: 'Last $_days days - ${money(gmv)} from ${curValid.length} orders',
      child: BarChartPro(
        values: perDay,
        labels: labels,
        color: pc,
        highlightLast: false,
        labelEvery: _days <= 7 ? 1 : (_days <= 30 ? (wide ? 3 : 6) : (wide ? 7 : 14)),
        format: money,
      ),
    );

    final board = AdminCard(
      title: 'Restaurant leaderboard',
      subtitle: 'Ranked by sales in this period',
      child: RankList(
        color: pc,
        emptyText: 'No sales in this period',
        items: [
          for (final e in ranked.take(8))
            RankItem(e.r.name, e.revenue, e.r.money(e.revenue), sub: '${e.orders} orders'),
        ],
      ),
    );

    final feed = AdminCard(
      title: 'Latest orders',
      subtitle: 'Live across every restaurant',
      child: recent.isEmpty
          ? const Padding(padding: EdgeInsets.all(8), child: Text('No orders in this period'))
          : Column(children: [
              for (var i = 0; i < recent.length; i++) ...[
                if (i > 0) const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: owner[recent[i]]!.primary.withValues(alpha: 0.16),
                      child: Icon(Icons.receipt_long_rounded, size: 18, color: owner[recent[i]]!.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${owner[recent[i]]!.name}  -  ${recent[i].shortId}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${recent[i].userName}  -  ${DateFormat('d MMM, h:mm a').format(recent[i].createdAt)}',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.55))),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(owner[recent[i]]!.money(recent[i].total), style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      StatusPill(recent[i].status),
                    ]),
                  ]),
                ),
              ],
            ]),
    );

    final alerts = AdminCard(
      title: 'Needs attention',
      subtitle: 'Restaurants that may need a nudge',
      child: attention.isEmpty
          ? Row(children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A)),
              const SizedBox(width: 10),
              Expanded(child: Text('Everything looks healthy - all restaurants are live and receiving orders.', style: TextStyle(color: t.colorScheme.onSurface.withValues(alpha: 0.7)))),
            ])
          : Column(children: [
              for (final a in attention)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: a.color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                      child: Icon(a.icon, color: a.color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a.r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(a.why, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                      ]),
                    ),
                    TextButton(onPressed: () => context.read<TenantController>().enter(a.r.id), child: const Text('Open')),
                  ]),
                ),
            ]),
    );

    Widget split(Widget a, Widget b) => wide
        ? IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(flex: 3, child: a),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: b),
            ]),
          )
        : Column(children: [a, const SizedBox(height: 16), b]);

    final cols = wide ? 4 : (width >= 600 ? 2 : 1);
    return MaxWidth(
      width: 1240,
      child: ListView(
        padding: EdgeInsets.all(wide ? 28 : 16),
        children: [
          PageHeader(
            title: 'Overview',
            subtitle: 'How the whole platform is performing, across every restaurant.',
            actions: [
              RangeSwitch(days: _days, onChanged: (d) => setState(() => _days = d)),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46), padding: const EdgeInsets.symmetric(horizontal: 18)),
                onPressed: () => exportCsv(context, 'platform-orders-last-${_days}d.csv', ordersToCsv(curAll), curAll.length),
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Export CSV'),
              ),
            ],
          ),
          LayoutBuilder(builder: (context, c) {
            const gap = 16.0;
            final w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(spacing: gap, runSpacing: gap, children: [for (final k in kpis) SizedBox(width: w, child: k)]);
          }),
          const SizedBox(height: 16),
          split(chart, board),
          const SizedBox(height: 16),
          split(feed, alerts),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
