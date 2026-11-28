import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/state/theme_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/repos/order_repo.dart';
import '../customer/order_tracking_view.dart' show callNumber;
import '../shared/chat_view.dart';

class RiderShell extends StatefulWidget {
  const RiderShell({super.key});

  @override
  State<RiderShell> createState() => _RiderShellState();
}

class _RiderShellState extends State<RiderShell> {
  int _index = 0;
  Stream<List<AppOrder>>? _stream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.read<SessionController>().uid;
    _stream ??= OrderRepo().watchForRider(uid ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant!;
    return Scaffold(
      appBar: AppBar(title: Text(['Deliveries', 'History', 'Profile'][_index])),
      body: StreamBuilder<List<AppOrder>>(
        stream: _stream,
        builder: (context, snap) {
          if (_index == 2) return _RiderProfile(r: r);
          if (snap.hasError) return ErrorView(snap.error);
          if (!snap.hasData) return const Loading();
          final all = snap.data!;
          final list = _index == 0
              ? all.where((o) => o.status == OrderStatus.outForDelivery).toList()
              : all.where((o) => o.status == OrderStatus.delivered).toList();
          if (list.isEmpty) {
            return EmptyView(
              icon: _index == 0 ? Icons.two_wheeler_rounded : Icons.history_rounded,
              title: _index == 0 ? 'No deliveries right now' : 'No completed deliveries yet',
              message: _index == 0 ? 'New assignments appear here instantly.' : null,
            );
          }
          return MaxWidth(
            width: 720,
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _DeliveryCard(order: list[i], r: r, active: _index == 0),
            ),
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.two_wheeler_outlined), selectedIcon: Icon(Icons.two_wheeler_rounded), label: 'Deliveries'),
          NavigationDestination(icon: Icon(Icons.history_rounded), label: 'History'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.order, required this.r, required this.active});
  final AppOrder order;
  final Restaurant r;
  final bool active;

  Future<void> _deliver(BuildContext context) async {
    if (!await confirm(context, 'Mark as delivered?', 'Confirm you have handed over the order and collected ${r.money(order.total)}.',
        action: 'Delivered')) {
      return;
    }
    try {
      await OrderRepo().updateStatus(order, OrderStatus.delivered);
    } catch (_) {
      if (context.mounted) showToast(context, 'Could not update the order', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(order.shortId, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const Spacer(),
            Text(r.money(order.total),
                style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: t.colorScheme.primary)),
          ]),
          Text(DateFormat('d MMM, h:mm a').format(order.createdAt), style: t.textTheme.bodySmall),
          const Divider(height: 24),
          Row(children: [
            const Icon(Icons.person_outline_rounded, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(order.userName, style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.location_on_outlined, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(order.address)),
          ]),
          const SizedBox(height: 8),
          Text(order.lines.map((l) => '${l.qty}× ${l.name}').join(', '),
              style: t.textTheme.bodySmall),
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Note: ${order.note}', style: t.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          ],
          if (active) ...[
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                  onPressed: () => callNumber(context, order.userPhone),
                  icon: const Icon(Icons.call_outlined, size: 18),
                  label: const Text('Call'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ChatView(orderId: order.id, title: 'Chat with ${order.userName}'))),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: const Text('Chat'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Open in maps',
                onPressed: () => launchUrl(
                    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': order.address}),
                    mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.map_outlined),
              ),
            ]),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => _deliver(context),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Mark as delivered'),
            ),
          ],
        ]),
      ),
    );
  }
}

class _RiderProfile extends StatelessWidget {
  const _RiderProfile({required this.r});
  final Restaurant r;

  @override
  Widget build(BuildContext context) {
    final u = context.watch<SessionController>().user;
    final theme = context.watch<ThemeController>();
    final t = Theme.of(context);
    return MaxWidth(
      width: 520,
      child: ListView(padding: const EdgeInsets.all(20), children: [
        const SizedBox(height: 12),
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: t.colorScheme.primary.withValues(alpha: 0.14),
            child: Icon(Icons.two_wheeler_rounded, size: 40, color: t.colorScheme.primary),
          ),
        ),
        const SizedBox(height: 14),
        Center(child: Text(u?.name.isNotEmpty == true ? u!.name : 'Rider',
            style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
        Center(child: Text(u?.phone ?? '')),
        const SizedBox(height: 6),
        Center(child: Text('Delivering for ${r.name}', style: t.textTheme.bodySmall)),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
                ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_outlined), label: Text('Auto')),
              ],
              selected: {theme.mode},
              onSelectionChanged: (s) => theme.setMode(s.first),
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            if (await confirm(context, 'Sign out?', 'You will stop receiving deliveries.', action: 'Sign out')) {
              if (context.mounted) {
                final s = context.read<SessionController>();
                final tenant = context.read<TenantController>();
                await s.signOut();
                await tenant.leave();
              }
            }
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign out'),
        ),
      ]),
    );
  }
}
