import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import 'admin_ui.dart';
import 'admin_widgets.dart';
import 'charts.dart';
import 'csv_export.dart';

/// Sales analytics for the restaurant owner: trends, peak hours, best sellers.
class InsightsView extends StatefulWidget {
  const InsightsView({super.key, required this.orders, required this.loading, this.error});
  final List<AppOrder> orders;
  final bool loading;
  final Object? error;

  @override
  State<InsightsView> createState() => _InsightsViewState();
}

class _InsightsViewState extends State<InsightsView> {
  int _days = 30;

  static bool _valid(AppOrder o) => o.status != OrderStatus.cancelled;

  static String _delta(double cur, double prev) {
    if (prev == 0) return cur == 0 ? 'No change' : 'New activity';
    final p = (cur - prev) / prev * 100;
    final arrow = p >= 0 ? '▲' : '▼';
    return '$arrow ${p.abs().toStringAsFixed(0)}% vs prev.';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.error != null) return ErrorView(widget.error);
    if (widget.loading) return const Loading();
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);
    final pc = t.colorScheme.primary;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 980;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: _days - 1));
    final prevStart = start.subtract(Duration(days: _days));

    final cur = widget.orders.where((o) => !o.createdAt.isBefore(start)).toList();
    final prev = widget.orders.where((o) => !o.createdAt.isBefore(prevStart) && o.createdAt.isBefore(start)).toList();
    final curValid = cur.where(_valid).toList();
    final prevValid = prev.where(_valid).toList();

    double sum(Iterable<AppOrder> l) => l.fold(0.0, (s, o) => s + o.total);
    final revenue = sum(curValid);
    final prevRevenue = sum(prevValid);
    final count = curValid.length;
    final avg = count == 0 ? 0.0 : revenue / count;
    final prevAvg = prevValid.isEmpty ? 0.0 : prevRevenue / prevValid.length;
    final cancelled = cur.length - curValid.length;
    final cancelRate = cur.isEmpty ? 0.0 : cancelled / cur.length * 100;

    // Daily series
    final days = List.generate(_days, (i) => start.add(Duration(days: i)));
    final perDayRevenue = List<double>.filled(_days, 0);
    final perDayCount = List<double>.filled(_days, 0);
    for (final o in curValid) {
      final i = DateTime(o.createdAt.year, o.createdAt.month, o.createdAt.day).difference(start).inDays;
      if (i >= 0 && i < _days) {
        perDayRevenue[i] += o.total;
        perDayCount[i] += 1;
      }
    }

    // Hours and weekdays
    final byHour = List<double>.filled(24, 0);
    final byWeekday = List<double>.filled(7, 0);
    for (final o in curValid) {
      byHour[o.createdAt.hour] += 1;
      byWeekday[o.createdAt.weekday - 1] += o.total;
    }

    // Products
    final qty = <String, int>{};
    final rev = <String, double>{};
    for (final o in curValid) {
      for (final l in o.lines) {
        qty[l.name] = (qty[l.name] ?? 0) + l.qty;
        rev[l.name] = (rev[l.name] ?? 0) + l.total;
      }
    }
    final top = rev.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    // Mix
    final byStatus = {for (final s in OrderStatus.values) s: cur.where((o) => o.status == s).length};
    final pay = <String, int>{};
    for (final o in curValid) {
      pay[o.paymentMethod] = (pay[o.paymentMethod] ?? 0) + 1;
    }

    // Highlights
    final busiestHour = byHour.indexOf(byHour.reduce((a, b) => a > b ? a : b));
    final bestDayIdx = byWeekday.indexOf(byWeekday.reduce((a, b) => a > b ? a : b));
    const weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    String hourText(int h) => DateFormat('h a').format(DateTime(2000, 1, 1, h));
    final hasData = count > 0;

    final kpis = [
      KpiCard(icon: Icons.payments_rounded, label: 'Revenue', value: r.money(revenue), color: pc, hint: _delta(revenue, prevRevenue), spark: perDayRevenue),
      KpiCard(icon: Icons.receipt_long_rounded, label: 'Orders', value: '$count', color: const Color(0xFF3B82F6), hint: _delta(count.toDouble(), prevValid.length.toDouble()), spark: perDayCount),
      KpiCard(icon: Icons.shopping_basket_rounded, label: 'Average order', value: r.money(avg), color: const Color(0xFF8B5CF6), hint: _delta(avg, prevAvg), spark: perDayRevenue),
      KpiCard(
        icon: Icons.block_rounded,
        label: 'Cancellation rate',
        value: '${cancelRate.toStringAsFixed(1)}%',
        color: cancelRate > 10 ? const Color(0xFFE5484D) : const Color(0xFF16A34A),
        hint: '$cancelled of ${cur.length} orders',
      ),
    ];

    final highlights = [
      Highlight(icon: Icons.schedule_rounded, title: 'Busiest hour', text: hasData ? '${hourText(busiestHour)} - ${hourText((busiestHour + 1) % 24)}' : 'Not enough data', color: const Color(0xFFF59E0B)),
      Highlight(icon: Icons.event_available_rounded, title: 'Best day', text: hasData ? weekdayNames[bestDayIdx] : 'Not enough data', color: const Color(0xFF16A34A)),
      Highlight(icon: Icons.emoji_events_rounded, title: 'Best seller', text: top.isEmpty ? 'Not enough data' : top.first.key, color: pc),
    ];

    final labels = [for (final d in days) DateFormat(_days <= 7 ? 'E' : 'd MMM').format(d)];
    final revenueCard = AdminCard(
      title: 'Revenue',
      subtitle: 'Last $_days days - ${r.money(revenue)} from $count orders',
      child: BarChartPro(
        values: perDayRevenue,
        labels: labels,
        color: pc,
        highlightLast: false,
        labelEvery: _days <= 7 ? 1 : (_days <= 30 ? (wide ? 3 : 6) : (wide ? 7 : 14)),
        format: r.money,
      ),
    );

    final hoursCard = AdminCard(
      title: 'Peak hours',
      subtitle: 'When customers order',
      child: BarChartPro(
        values: byHour,
        labels: [for (var h = 0; h < 24; h++) DateFormat('ha').format(DateTime(2000, 1, 1, h)).toLowerCase()],
        color: const Color(0xFFF59E0B),
        highlightLast: false,
        labelEvery: 6,
        format: (v) => '${v.toStringAsFixed(0)} orders',
      ),
    );

    final productsCard = AdminCard(
      title: 'Best sellers',
      subtitle: 'Top products by revenue',
      child: RankList(
        color: pc,
        emptyText: 'No sales in this period',
        items: [
          for (final e in top.take(6)) RankItem(e.key, e.value, r.money(e.value), sub: '${qty[e.key]} sold'),
        ],
      ),
    );

    final weekdayCard = AdminCard(
      title: 'Sales by weekday',
      subtitle: 'Plan your staffing and stock',
      child: BarChartPro(
        values: byWeekday,
        labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        color: const Color(0xFF8B5CF6),
        highlightLast: false,
        height: 200,
        format: r.money,
      ),
    );

    final mixCard = AdminCard(
      title: 'Order outcomes',
      subtitle: 'Status of every order in this period',
      child: Column(children: [
        RankList(
          color: const Color(0xFF3B82F6),
          items: [
            for (final s in OrderStatus.values)
              if ((byStatus[s] ?? 0) > 0) RankItem(s.label, (byStatus[s] ?? 0).toDouble(), '${byStatus[s]}'),
          ],
          emptyText: 'No orders in this period',
        ),
        if (pay.isNotEmpty) ...[
          const Divider(height: 28),
          Align(alignment: Alignment.centerLeft, child: Text('Payment methods', style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
          const SizedBox(height: 6),
          RankList(
            color: const Color(0xFF16A34A),
            items: [
              for (final e in (pay.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))) RankItem(e.key, e.value.toDouble(), '${e.value}'),
            ],
          ),
        ],
      ]),
    );

    Widget grid(List<Widget> children, int cols) => LayoutBuilder(builder: (context, c) {
          const gap = 16.0;
          final w = (c.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(spacing: gap, runSpacing: gap, children: [for (final k in children) SizedBox(width: w, child: k)]);
        });

    Widget split(Widget a, Widget b, {int fa = 3, int fb = 2}) => wide
        ? IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(flex: fa, child: a),
              const SizedBox(width: 16),
              Expanded(flex: fb, child: b),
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
            title: 'Insights',
            subtitle: 'Understand what sells, when, and how your restaurant is trending.',
            actions: [
              RangeSwitch(days: _days, onChanged: (d) => setState(() => _days = d)),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46), padding: const EdgeInsets.symmetric(horizontal: 18)),
                onPressed: () => exportCsv(context, 'orders-${r.code.toLowerCase()}-last-${_days}d.csv', ordersToCsv(cur), cur.length),
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Export CSV'),
              ),
            ],
          ),
          grid(kpis, cols),
          const SizedBox(height: 16),
          grid(highlights, wide ? 3 : (width >= 600 ? 3 : 1)),
          const SizedBox(height: 16),
          split(revenueCard, hoursCard),
          const SizedBox(height: 16),
          split(productsCard, mixCard),
          const SizedBox(height: 16),
          weekdayCard,
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
