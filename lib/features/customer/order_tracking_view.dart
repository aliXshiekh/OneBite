import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/repos/order_repo.dart';
import '../shared/chat_view.dart';
import 'cart_view.dart';

Future<void> callNumber(BuildContext context, String phone) async {
  final ok = await launchUrl(Uri(scheme: 'tel', path: phone));
  if (!ok && context.mounted) showToast(context, 'Cannot open the dialer', error: true);
}

class OrderTrackingView extends StatefulWidget {
  const OrderTrackingView({super.key, required this.orderId});
  final String orderId;

  @override
  State<OrderTrackingView> createState() => _OrderTrackingViewState();
}

class _OrderTrackingViewState extends State<OrderTrackingView> {
  final _repo = OrderRepo();
  late final Stream<AppOrder?> _stream = _repo.watchOrder(widget.orderId);

  Future<void> _cancel(AppOrder o) async {
    if (!await confirm(context, 'Cancel order?', 'This cannot be undone.',
        action: 'Cancel order', danger: true)) {
      return;
    }
    try {
      await _repo.updateStatus(o, OrderStatus.cancelled);
    } catch (_) {
      if (mounted) showToast(context, 'Could not cancel the order', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Order status')),
      body: StreamBuilder<AppOrder?>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const Loading();
          final o = snap.data;
          if (o == null) {
            return const EmptyView(icon: Icons.receipt_long_rounded, title: 'Order not found');
          }
          return MaxWidth(
            width: 720,
            child: ListView(padding: const EdgeInsets.all(20), children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text('Order ${o.shortId}',
                          style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const Spacer(),
                      StatusPill(o.status),
                    ]),
                    const SizedBox(height: 4),
                    Text(DateFormat('d MMM yyyy, h:mm a').format(o.createdAt), style: t.textTheme.bodySmall),
                    const SizedBox(height: 18),
                    _Timeline(status: o.status),
                    const SizedBox(height: 6),
                    Text(o.status.hint,
                        style: t.textTheme.bodyMedium
                            ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.7))),
                  ]),
                ),
              ),
              if (o.riderId.isNotEmpty && o.status != OrderStatus.cancelled) ...[
                const SizedBox(height: 14),
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: t.colorScheme.primary.withValues(alpha: 0.12),
                      child: Icon(Icons.two_wheeler_rounded, color: t.colorScheme.primary),
                    ),
                    title: Text(o.riderName.isEmpty ? 'Your rider' : o.riderName,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Delivery partner'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton.filledTonal(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ChatView(orderId: o.id, title: 'Chat with rider'))),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                      ),
                      if (o.riderPhone.isNotEmpty)
                        IconButton.filledTonal(
                          onPressed: () => callNumber(context, o.riderPhone),
                          icon: const Icon(Icons.call_outlined),
                        ),
                    ]),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _Details(o: o, r: r),
              if (o.status == OrderStatus.placed) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: t.colorScheme.error,
                      side: BorderSide(color: t.colorScheme.error.withValues(alpha: 0.5))),
                  onPressed: () => _cancel(o),
                  child: const Text('Cancel order'),
                ),
              ],
              const SizedBox(height: 24),
            ]),
          );
        },
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    if (status == OrderStatus.cancelled) {
      return Row(children: [
        Icon(Icons.cancel_rounded, color: t.colorScheme.error),
        const SizedBox(width: 8),
        Text('Order cancelled', style: TextStyle(color: t.colorScheme.error, fontWeight: FontWeight.w700)),
      ]);
    }
    const steps = [
      (OrderStatus.placed, 'Placed', Icons.receipt_long_rounded),
      (OrderStatus.preparing, 'Preparing', Icons.soup_kitchen_rounded),
      (OrderStatus.outForDelivery, 'On the way', Icons.two_wheeler_rounded),
      (OrderStatus.delivered, 'Delivered', Icons.check_circle_rounded),
    ];
    final current = steps.indexWhere((s) => s.$1 == status);
    return Row(children: [
      for (var i = 0; i < steps.length; i++) ...[
        Expanded(
          child: Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i <= current ? t.colorScheme.primary : t.colorScheme.surfaceContainer,
              ),
              child: Icon(steps[i].$3,
                  size: 22,
                  color: i <= current
                      ? t.colorScheme.onPrimary
                      : t.colorScheme.onSurface.withValues(alpha: 0.4)),
            ),
            const SizedBox(height: 6),
            Text(steps[i].$2,
                textAlign: TextAlign.center,
                style: t.textTheme.labelSmall?.copyWith(
                    fontWeight: i == current ? FontWeight.w800 : FontWeight.w500)),
          ]),
        ),
      ],
    ]);
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.o, required this.r});
  final AppOrder o;
  final Restaurant r;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Items', style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final l in o.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Text('${l.qty}×', style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(width: 10),
                Expanded(child: Text(l.name)),
                Text(r.money(l.total)),
              ]),
            ),
          const Divider(height: 24),
          BillRows(
            r: r,
            p: Pricing(
                subtotal: o.subtotal, discount: o.discount, tax: o.tax, delivery: o.deliveryFee, total: o.total, promoCode: o.promoCode, promoDiscount: o.promoDiscount),
          ),
          const Divider(height: 24),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.location_on_outlined, size: 20, color: t.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(o.address)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.payments_outlined, size: 20, color: t.colorScheme.primary),
            const SizedBox(width: 8),
            Text(o.paymentMethod),
          ]),
          if (o.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.edit_note_rounded, size: 20, color: t.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(o.note)),
            ]),
          ],
        ]),
      ),
    );
  }
}
