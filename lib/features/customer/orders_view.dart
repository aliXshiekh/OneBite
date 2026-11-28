import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/repos/order_repo.dart';
import 'order_tracking_view.dart';

class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  Stream<List<AppOrder>>? _stream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.read<SessionController>().uid;
    _stream ??= uid == null ? const Stream.empty() : OrderRepo().watchForCustomer(uid);
  }

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My orders'),
          bottom: const TabBar(tabs: [Tab(text: 'Active'), Tab(text: 'History')]),
        ),
        body: StreamBuilder<List<AppOrder>>(
          stream: _stream,
          builder: (context, snap) {
            if (snap.hasError) return ErrorView(snap.error);
            if (!snap.hasData) return const Loading();
            final all = snap.data!;
            final active = all.where((o) => o.status.isActive).toList();
            final past = all.where((o) => !o.status.isActive).toList();
            Widget list(List<AppOrder> items, String empty) => items.isEmpty
                ? EmptyView(icon: Icons.receipt_long_outlined, title: empty)
                : MaxWidth(
                    width: 720,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final o = items[i];
                        final t = Theme.of(context);
                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => Navigator.push(
                                context, MaterialPageRoute(builder: (_) => OrderTrackingView(orderId: o.id))),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Text(o.shortId,
                                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                                  const Spacer(),
                                  StatusPill(o.status),
                                ]),
                                const SizedBox(height: 8),
                                Text(o.lines.map((l) => '${l.qty}× ${l.name}').join(', '),
                                    maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 10),
                                Row(children: [
                                  Text(DateFormat('d MMM, h:mm a').format(o.createdAt),
                                      style: t.textTheme.bodySmall),
                                  const Spacer(),
                                  Text(r.money(o.total),
                                      style: t.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800, color: t.colorScheme.primary)),
                                ]),
                              ]),
                            ),
                          ),
                        );
                      },
                    ),
                  );
            return TabBarView(children: [
              list(active, 'No active orders'),
              list(past, 'No past orders yet'),
            ]);
          },
        ),
      ),
    );
  }
}
