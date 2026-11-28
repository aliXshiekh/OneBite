import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/session_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/chat.dart';
import '../../data/repos/misc_repos.dart';

/// Live chat attached to an order. Customer, assigned rider and the
/// restaurant can all take part.
class ChatView extends StatefulWidget {
  const ChatView({super.key, required this.orderId, required this.title});
  final String orderId;
  final String title;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _repo = ChatRepo();
  final _text = TextEditingController();
  late final Stream<List<ChatMessage>> _stream = _repo.watch(widget.orderId);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final msg = _text.text.trim();
    final uid = context.read<SessionController>().uid;
    if (msg.isEmpty || uid == null) return;
    _text.clear();
    try {
      await _repo.send(widget.orderId, uid, msg);
    } catch (_) {
      if (mounted) showToast(context, 'Message not sent', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<SessionController>().uid;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: MaxWidth(
        width: 720,
        child: Column(children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) return ErrorView(snap.error);
                if (!snap.hasData) return const Loading();
                final msgs = snap.data!;
                if (msgs.isEmpty) {
                  return const EmptyView(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'No messages yet',
                      message: 'Say hello to start the conversation.');
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: msgs.length,
                  itemBuilder: (_, i) {
                    final m = msgs[msgs.length - 1 - i];
                    final mine = m.senderId == me;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
                        decoration: BoxDecoration(
                          color: mine ? t.colorScheme.primary : t.colorScheme.surface,
                          border: mine ? null : Border.all(color: t.colorScheme.outlineVariant),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(m.text,
                                style: TextStyle(color: mine ? t.colorScheme.onPrimary : t.colorScheme.onSurface)),
                            const SizedBox(height: 3),
                            Text(DateFormat('h:mm a').format(m.sentAt),
                                style: TextStyle(
                                    fontSize: 10,
                                    color: (mine ? t.colorScheme.onPrimary : t.colorScheme.onSurface)
                                        .withValues(alpha: 0.6))),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(hintText: 'Message…'),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(onPressed: _send, icon: const Icon(Icons.send_rounded)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
