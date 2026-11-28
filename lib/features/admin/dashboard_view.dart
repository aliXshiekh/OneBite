import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/repos/misc_repos.dart';
import 'admin_ui.dart';
import 'admin_widgets.dart';
import 'web_skin.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.orders,
    required this.loading,
    this.error,
  });
  final List<AppOrder> orders;
  final bool loading;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    if (error != null) return ErrorView(error);
    if (loading) return const Loading();
    final r = context.watch<TenantController>().restaurant!;
    final name = context.watch<SessionController>().user?.name ?? '';
    final t = Theme.of(context);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool counts(AppOrder o) => o.status != OrderStatus.cancelled;

    final todays = orders.where((o) => !o.createdAt.isBefore(today)).toList();
    final todaysValid = todays.where(counts).toList();
    final revenue = todaysValid.fold<double>(0, (s, o) => s + o.total);
    final active = orders.where((o) => o.status.isActive).length;
    final avg = todaysValid.isEmpty ? 0.0 : revenue / todaysValid.length;

    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final perDay = days.map((d) {
      final next = d.add(const Duration(days: 1));
      return orders
          .where(
            (o) =>
                counts(o) &&
                !o.createdAt.isBefore(d) &&
                o.createdAt.isBefore(next),
          )
          .fold<double>(0, (s, o) => s + o.total);
    }).toList();

    final perCount = days.map((d) {
      final next = d.add(const Duration(days: 1));
      return orders
          .where(
            (o) =>
                counts(o) &&
                !o.createdAt.isBefore(d) &&
                o.createdAt.isBefore(next),
          )
          .length
          .toDouble();
    }).toList();
    final qty = <String, int>{};
    for (final o in orders.where(counts)) {
      for (final l in o.lines) {
        qty[l.name] = (qty[l.name] ?? 0) + l.qty;
      }
    }
    final top = qty.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final byStatus = {
      for (final s in OrderStatus.values)
        s: orders.where((o) => o.status == s).length,
    };

    final wide = MediaQuery.sizeOf(context).width >= 900;
    final hour = now.hour;
    final greet = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final first = name.trim().isEmpty
        ? ''
        : ', ${name.trim().split(' ').first}';

    final muted = t.colorScheme.onSurface.withValues(alpha: 0.62);
    final pc = t.colorScheme.primary;
    final hero = Container(
      constraints: const BoxConstraints(minHeight: 168),
      padding: const EdgeInsets.fromLTRB(32, 22, 24, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Skin.wash(pc, t.brightness, 0.10),
            Skin.wash(pc, t.brightness, 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: pc.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: first.isEmpty ? greet : '$greet,'),
                      if (first.isNotEmpty)
                        TextSpan(
                          text: first.substring(1),
                          style: TextStyle(color: pc),
                        ),
                    ],
                  ),
                  style: t.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    fontSize: 34,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  active > 0
                      ? '$active order${active == 1 ? '' : 's'} need attention right now.'
                      : todaysValid.isEmpty
                      ? 'No orders yet today. Share your QR code to get started.'
                      : 'All caught up - ${todaysValid.length} order${todaysValid.length == 1 ? '' : 's'} today.',
                  style: t.textTheme.bodyLarge?.copyWith(color: muted),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 15, color: muted),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy').format(now),
                      style: t.textTheme.labelLarge?.copyWith(color: muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (wide) ...[
            SizedBox(
              width: 210,
              height: 120,
              child: OverflowBox(
                maxHeight: 190,
                maxWidth: 210,
                child: FoodArt(name: r.name, size: 190),
              ),
            ),
            const SizedBox(width: 12),
            _OpenToggle(r: r),
          ],
        ],
      ),
    );

    final kpis = [
      KpiCard(
        icon: Icons.receipt_long_rounded,
        label: 'Orders today',
        value: '${todaysValid.length}',
        color: pc,
        hint: '${orders.length} all time',
        spark: perCount,
      ),
      KpiCard(
        icon: Icons.payments_rounded,
        label: 'Revenue today',
        value: r.money(revenue),
        color: const Color(0xFF16A34A),
        hint: 'Last 7 days ${r.money(perDay.fold(0.0, (a, b) => a + b))}',
        spark: perDay,
      ),
      KpiCard(
        icon: Icons.local_fire_department_rounded,
        label: 'Active now',
        value: '$active',
        color: const Color(0xFFF59E0B),
        hint: 'Placed, preparing, on the way',
        spark: const [2, 3, 2, 4, 3, 5, 4],
      ),
      KpiCard(
        icon: Icons.trending_up_rounded,
        label: 'Average order',
        value: r.money(avg),
        color: const Color(0xFF8B5CF6),
        hint: 'Today',
        spark: perDay,
      ),
    ];

    final chart = AdminCard(
      title: 'Revenue',
      subtitle: 'Last 7 days - ${r.money(perDay.fold(0.0, (a, b) => a + b))}',
      child: SizedBox(
        height: 240,
        child: Stack(
          children: [
            Positioned.fill(
              bottom: 32,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 5; i++)
                    Divider(
                      height: 1,
                      color: t.colorScheme.outlineVariant.withValues(
                        alpha: 0.7,
                      ),
                    ),
                ],
              ),
            ),
            _BarChart(
              values: perDay,
              labels: [for (final d in days) DateFormat('E').format(d)],
              color: t.colorScheme.primary,
              money: r,
            ),
          ],
        ),
      ),
    );

    final statusCard = AdminCard(
      title: 'Order pipeline',
      subtitle: 'Where your orders are right now',
      child: Stack(
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            child: Icon(
              Icons.shopping_bag_rounded,
              size: 130,
              color: pc.withValues(alpha: 0.14),
            ),
          ),
          Column(
            children: [
              for (final s in OrderStatus.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: StatusPill.colorOf(s),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${byStatus[s]}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 130),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    final maxQty = top.isEmpty ? 1 : top.first.value;
    final topCard = AdminCard(
      title: 'Best sellers',
      subtitle: 'Most ordered products',
      child: top.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(8),
              child: Text('No sales yet'),
            )
          : Column(
              children: [
                for (final e in top.take(5))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                e.key,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${e.value} sold',
                              style: TextStyle(
                                color: t.colorScheme.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: e.value / maxQty,
                            minHeight: 6,
                            backgroundColor: t.colorScheme.primary.withValues(
                              alpha: 0.12,
                            ),
                            color: t.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );

    final recent = AdminCard(
      title: 'Recent orders',
      child: orders.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(8),
              child: Text('No orders yet'),
            )
          : Column(
              children: [
                for (var i = 0; i < orders.take(6).length; i++) ...[
                  if (i > 0) const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: StatusPill.colorOf(
                            orders[i].status,
                          ).withValues(alpha: 0.14),
                          child: Icon(
                            Icons.receipt_long_rounded,
                            size: 18,
                            color: StatusPill.colorOf(orders[i].status),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${orders[i].shortId} - ${orders[i].userName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                DateFormat(
                                  'd MMM, h:mm a',
                                ).format(orders[i].createdAt),
                                style: t.textTheme.bodySmall?.copyWith(
                                  color: t.colorScheme.onSurface.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              r.money(orders[i].total),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusPill(orders[i].status),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );

    return MaxWidth(
      width: 1240,
      child: ListView(
        padding: EdgeInsets.all(wide ? 28 : 16),
        children: [
          hero,
          if (!wide) ...[
            const SizedBox(height: 12),
            _OpenToggle(r: r, light: false),
          ],
          const SizedBox(height: 18),
          if (wide)
            Row(
              children: [
                for (var i = 0; i < kpis.length; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  Expanded(child: kpis[i]),
                ],
              ],
            )
          else ...[
            for (final k in kpis) ...[k, const SizedBox(height: 12)],
          ],
          const SizedBox(height: 6),
          if (wide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 3, child: chart),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: statusCard),
                ],
              ),
            )
          else ...[
            chart,
            const SizedBox(height: 14),
            statusCard,
          ],
          const SizedBox(height: 16),
          if (wide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 3, child: recent),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: topCard),
                ],
              ),
            )
          else ...[
            topCard,
            const SizedBox(height: 14),
            recent,
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Open / closed switch. [light] = shown on the dark hero banner.
class _OpenToggle extends StatelessWidget {
  const _OpenToggle({required this.r, this.light = true});
  final Restaurant r;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final fg = t.colorScheme.onSurface;
    final sw = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              r.isOpen ? 'Accepting orders' : 'Closed',
              style: TextStyle(color: fg, fontWeight: FontWeight.w800),
            ),
            Text(
              r.isOpen ? 'Tap to pause' : 'Tap to reopen',
              style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Switch(
          value: r.isOpen,
          onChanged: (v) async {
            try {
              await RestaurantRepo().updateSettings(r.id, {'isOpen': v});
            } catch (_) {
              if (context.mounted)
                showToast(context, 'Could not update status', error: true);
            }
          },
        ),
      ],
    );
    if (light)
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: softCard(context, radius: 24),
        child: sw,
      );
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Align(alignment: Alignment.centerRight, child: sw),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.values,
    required this.labels,
    required this.color,
    required this.money,
  });
  final List<double> values;
  final List<String> labels;
  final Color color;
  final Restaurant money;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final max = values.fold<double>(0, (a, b) => b > a ? b : a);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (values[i] > 0)
                    FittedBox(
                      child: Text(
                        money.money(values[i]),
                        style: t.textTheme.labelSmall,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: FractionallySizedBox(
                      heightFactor: max == 0
                          ? 0.02
                          : (values[i] / max).clamp(0.02, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: i == values.length - 1
                              ? Skin.gradient(color)
                              : null,
                          color: i == values.length - 1
                              ? null
                              : color.withValues(alpha: 0.2),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    labels[i],
                    style: t.textTheme.labelSmall?.copyWith(
                      fontWeight: i == values.length - 1
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
