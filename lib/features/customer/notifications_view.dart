import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/inbox_controller.dart';
import '../../core/widgets/common.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  void initState() {
    super.initState();
    // Opening the screen marks everything as seen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<InboxController>().markAllRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final inbox = context.watch<InboxController>();
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (inbox.items.isNotEmpty)
            TextButton(
              onPressed: () async {
                if (await confirm(context, 'Clear all?', 'Remove every notification.', action: 'Clear')) {
                  await inbox.clear();
                }
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: inbox.items.isEmpty
          ? const EmptyView(
              icon: Icons.notifications_off_outlined,
              title: 'No notifications',
              message: 'Order updates will show up here.')
          : MaxWidth(
              width: 700,
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: inbox.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final n = inbox.items[i];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: t.colorScheme.primary.withValues(alpha: 0.12),
                        child: Icon(Icons.receipt_long_rounded, color: t.colorScheme.primary),
                      ),
                      title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${n.body}\n${DateFormat('d MMM, h:mm a').format(n.createdAt)}'),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
    );
  }
}
