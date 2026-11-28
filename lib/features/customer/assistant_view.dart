import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/assistant_controller.dart';
import '../../core/state/catalog_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';

class AssistantView extends StatefulWidget {
  const AssistantView({super.key});

  @override
  State<AssistantView> createState() => _AssistantViewState();
}

class _AssistantViewState extends State<AssistantView> {
  final _text = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final q = preset ?? _text.text;
    if (q.trim().isEmpty) return;
    final r = context.read<TenantController>().restaurant!;
    final c = context.read<CatalogController>();
    _text.clear();
    context.read<AssistantController>().send(q, r, c.categories, c.allItems);
    Future.delayed(const Duration(milliseconds: 250), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent + 120,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AssistantController>();
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);
    final suggestions = ['What is on the menu?', 'Delivery charges?', 'Any offers today?', 'Cheapest items'];

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: t.colorScheme.primary,
            child: Icon(Icons.auto_awesome_rounded, size: 16, color: t.colorScheme.onPrimary),
          ),
          const SizedBox(width: 10),
          const Text('Food assistant'),
        ]),
        actions: [
          if (a.messages.isNotEmpty)
            IconButton(
                tooltip: 'New chat',
                onPressed: () => context.read<AssistantController>().reset(),
                icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: MaxWidth(
        width: 720,
        child: Column(children: [
          Expanded(
            child: a.messages.isEmpty
                ? ListView(padding: const EdgeInsets.all(24), children: [
                    const SizedBox(height: 40),
                    EmptyViewInline(
                        title: 'Hi! I\'m the ${r.name} assistant',
                        message: 'Ask about the menu, prices, delivery or offers.'),
                    const SizedBox(height: 24),
                    Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                      for (final s in suggestions) ActionChip(label: Text(s), onPressed: () => _send(s)),
                    ]),
                  ])
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: a.messages.length + (a.typing ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == a.messages.length) {
                        return const _Bubble(text: '…', mine: false);
                      }
                      final m = a.messages[i];
                      return _Bubble(text: m.text, mine: m.fromUser);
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
                    decoration: const InputDecoration(hintText: 'Type your question…'),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: a.typing ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class EmptyViewInline extends StatelessWidget {
  const EmptyViewInline({super.key, required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(children: [
      Icon(Icons.auto_awesome_rounded, size: 44, color: t.colorScheme.primary),
      const SizedBox(height: 14),
      Text(title,
          textAlign: TextAlign.center,
          style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(message, textAlign: TextAlign.center, style: t.textTheme.bodyMedium),
    ]);
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine});
  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        decoration: BoxDecoration(
          color: mine ? t.colorScheme.primary : t.colorScheme.surface,
          border: mine ? null : Border.all(color: t.colorScheme.outlineVariant),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
        ),
        child: Text(text,
            style: TextStyle(color: mine ? t.colorScheme.onPrimary : t.colorScheme.onSurface, height: 1.4)),
      ),
    );
  }
}
