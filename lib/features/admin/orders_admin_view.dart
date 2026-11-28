import 'package:flutter/material.dart';

import 'admin_ui.dart';
import 'csv_export.dart';
import 'web_skin.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/repos/misc_repos.dart';
import '../../data/repos/order_repo.dart';
import '../customer/order_tracking_view.dart' show callNumber;
import '../shared/chat_view.dart';

class OrdersAdminView extends StatefulWidget {
  const OrdersAdminView({
    super.key,
    required this.orders,
    required this.loading,
    this.error,
  });
  final List<AppOrder> orders;
  final bool loading;
  final Object? error;

  @override
  State<OrdersAdminView> createState() => _OrdersAdminViewState();
}

class _OrdersAdminViewState extends State<OrdersAdminView> {
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.error;
    final loading = widget.loading;
    final q = _q;
    final orders = q.isEmpty
        ? widget.orders
        : widget.orders
            .where((o) =>
                o.shortId.toLowerCase().contains(q) ||
                o.userName.toLowerCase().contains(q) ||
                o.userPhone.toLowerCase().contains(q))
            .toList();
    if (error != null) return ErrorView(error);
    if (loading) return const Loading();
    final r = context.watch<TenantController>().restaurant!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<AppOrder> by(OrderStatus s) =>
        orders.where((o) => o.status == s).toList();
    final done = orders
        .where(
          (o) =>
              !o.status.isActive &&
              !o.createdAt.isBefore(today.subtract(const Duration(days: 1))),
        )
        .toList();

    final tabs = [
      ('New', by(OrderStatus.placed)),
      ('Preparing', by(OrderStatus.preparing)),
      ('On the way', by(OrderStatus.outForDelivery)),
      ('Completed', done),
    ];

    final wide = MediaQuery.sizeOf(context).width >= 860;
    final cs = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: tabs.length,
      child: MaxWidth(
        width: 1240,
        child: Column(
        children: [
          if (wide)
            SizedBox(width: double.infinity, child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
              child: PageHeader(
                title: 'Orders',
                subtitle:
                    'Accept, prepare and dispatch orders. New orders appear here the moment they are placed.',
                actions: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46), padding: const EdgeInsets.symmetric(horizontal: 18)),
                    onPressed: () => exportCsv(context, 'orders-${DateFormat('yyyyMMdd').format(DateTime.now())}.csv', ordersToCsv(widget.orders), widget.orders.length),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('Export CSV'),
                  ),
                ],
              ),
            )),
          Padding(
            padding: EdgeInsets.fromLTRB(wide ? 28 : 12, wide ? 4 : 8, wide ? 28 : 12, 12),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search by order number, customer or phone',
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
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: wide ? 28 : 12, vertical: wide ? 0 : 8),
            padding: const EdgeInsets.all(5),
            decoration: softCard(context, radius: 40),
            child: TabBar(
            isScrollable: MediaQuery.sizeOf(context).width < 520,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              gradient: Skin.gradient(cs.primary),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [BoxShadow(color: cs.primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            labelColor: cs.onPrimary,
            unselectedLabelColor: cs.onSurface.withValues(alpha: 0.7),
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            tabs: [
              for (final tab in tabs)
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(tab.$1),
                      if (tab.$2.isNotEmpty && tab.$1 != 'Completed') ...[
                        const SizedBox(width: 6),
                        Badge(label: Text('${tab.$2.length}')),
                      ],
                    ],
                  ),
                ),
            ],
          ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              children: [
                for (final tab in tabs)
                  tab.$2.isEmpty
                      ? EmptyView(
                          icon: Icons.inbox_outlined,
                          title: 'No ${tab.$1.toLowerCase()} orders',
                        )
                      : MaxWidth(
                          width: 1240,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(20),
                            itemCount: tab.$2.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 14),
                            itemBuilder: (_, i) =>
                                _OrderCard(order: tab.$2[i], r: r),
                          ),
                        ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  const _OrderCard({required this.order, required this.r});
  final AppOrder order;
  final Restaurant r;

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _busy = false;
  final _repo = OrderRepo();

  Future<void> _run(Future<void> Function() job, String error) async {
    setState(() => _busy = true);
    try {
      await job();
    } catch (_) {
      if (mounted) showToast(context, error, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    if (await confirm(
      context,
      'Reject this order?',
      'The customer will be notified.',
      action: 'Reject',
      danger: true,
    )) {
      _run(
        () => _repo.updateStatus(widget.order, OrderStatus.cancelled),
        'Could not reject the order',
      );
    }
  }

  Future<void> _assignRider() async {
    final rider = await showModalBottomSheet<Rider>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _RiderPicker(),
    );
    if (rider != null) {
      _run(
        () => _repo.updateStatus(
          widget.order,
          OrderStatus.outForDelivery,
          riderId: rider.uid,
          riderName: rider.name,
          riderPhone: rider.phone,
        ),
        'Could not assign the rider',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final r = widget.r;
    final t = Theme.of(context);

    Widget? actions;
    switch (o.status) {
      case OrderStatus.placed:
        actions = Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: t.colorScheme.error,
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: _busy ? null : _reject,
                child: const Text('Reject'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => _repo.updateStatus(o, OrderStatus.preparing),
                        'Could not accept the order',
                      ),
                child: const Text('Accept order'),
              ),
            ),
          ],
        );
      case OrderStatus.preparing:
        actions = FilledButton.icon(
          onPressed: _busy ? null : _assignRider,
          icon: const Icon(Icons.two_wheeler_rounded),
          label: const Text('Assign rider & dispatch'),
        );
      case OrderStatus.outForDelivery:
        actions = Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatView(
                      orderId: o.id,
                      title: 'Order ${o.shortId} chat',
                    ),
                  ),
                ),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                label: const Text('Chat'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => _repo.updateStatus(o, OrderStatus.delivered),
                        'Could not update the order',
                      ),
                child: const Text('Mark delivered'),
              ),
            ),
          ],
        );
      default:
        actions = null;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  o.shortId,
                  style: t.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 10),
                StatusPill(o.status),
                const Spacer(),
                Text(
                  r.money(o.total),
                  style: t.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: t.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              DateFormat('d MMM yyyy, h:mm a').format(o.createdAt),
              style: t.textTheme.bodySmall,
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    o.userName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (o.userPhone.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => callNumber(context, o.userPhone),
                    icon: const Icon(Icons.call_outlined, size: 16),
                    label: Text(o.userPhone),
                  ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(o.address)),
              ],
            ),
            const SizedBox(height: 12),
            for (final l in o.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Text(
                      '${l.qty}×',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l.name)),
                    Text(r.money(l.total)),
                  ],
                ),
              ),
            if (o.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: t.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.edit_note_rounded, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(o.note)),
                  ],
                ),
              ),
            ],
            if (o.riderName.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.two_wheeler_rounded,
                    size: 18,
                    color: t.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Rider: ${o.riderName}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
            if (actions != null) ...[const SizedBox(height: 16), actions],
          ],
        ),
      ),
    );
  }
}

class _RiderPicker extends StatelessWidget {
  const _RiderPicker();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<List<Rider>>(
        stream: RiderRepo().watch(),
        builder: (context, snap) {
          if (snap.hasError)
            return const SizedBox(height: 200, child: ErrorView('error'));
          if (!snap.hasData)
            return const SizedBox(height: 200, child: Loading());
          final riders = snap.data!.where((r) => r.canDeliver).toList();
          if (riders.isEmpty) {
            return const SizedBox(
              height: 260,
              child: EmptyView(
                icon: Icons.two_wheeler_rounded,
                title: 'No riders available',
                message:
                    'Add riders in the Riders tab. They become available after their first sign-in.',
              ),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose a rider',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (final r in riders)
                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.two_wheeler_rounded),
                  ),
                  title: Text(r.name.isEmpty ? r.phone : r.name),
                  subtitle: Text(r.phone),
                  onTap: () => Navigator.pop(context, r),
                ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}
