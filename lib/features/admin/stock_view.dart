import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/catalog_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/menu.dart';
import '../../data/repos/menu_repo.dart';
import 'admin_ui.dart';
import 'web_skin.dart';

/// One-tap stock board: mark items sold out (now, for today, or until restocked).
class StockView extends StatefulWidget {
  const StockView({super.key});

  @override
  State<StockView> createState() => _StockViewState();
}

class _StockViewState extends State<StockView> {
  final _repo = MenuRepo();
  final _search = TextEditingController();
  String _q = '';
  String _filter = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() job) async {
    try {
      await job();
    } catch (_) {
      if (mounted) showToast(context, 'Could not update stock', error: true);
    }
  }

  static DateTime _tomorrow() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day).add(const Duration(days: 1));
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);
    final pc = t.colorScheme.primary;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.6);

    final items = catalog.allItems;
    final cats = catalog.allCategories;
    final sold = items.where((i) => !i.isAvailable).length;
    final temp = items.where((i) => i.availableFlag && i.isSoldOutTemporarily).length;

    bool matches(MenuItem i) {
      final okQ = _q.isEmpty || i.name.toLowerCase().contains(_q);
      final okF = switch (_filter) {
        'In stock' => i.isAvailable,
        'Sold out' => !i.isAvailable,
        _ => true,
      };
      return okQ && okF;
    }

    final kpis = [
      KpiCard(icon: Icons.inventory_2_rounded, label: 'Menu items', value: '${items.length}', color: pc, hint: '${cats.length} categories', watermark: Icons.inventory_2_rounded),
      KpiCard(icon: Icons.check_circle_rounded, label: 'In stock', value: '${items.length - sold}', color: const Color(0xFF16A34A), hint: 'Customers can order these', watermark: Icons.check_circle_rounded),
      KpiCard(icon: Icons.remove_shopping_cart_rounded, label: 'Sold out', value: '$sold', color: const Color(0xFFE5484D), hint: sold == 0 ? 'Nothing hidden' : 'Hidden from customers', watermark: Icons.remove_shopping_cart_rounded),
      KpiCard(icon: Icons.update_rounded, label: 'Back tomorrow', value: '$temp', color: const Color(0xFFF59E0B), hint: 'Restock automatically', watermark: Icons.update_rounded),
    ];
    final cols = wide ? 4 : (width >= 600 ? 2 : 1);

    final sections = <Widget>[];
    for (final c in cats) {
      final inCat = items.where((i) => i.categoryId == c.id).toList();
      final shown = inCat.where(matches).toList();
      if (shown.isEmpty) continue;
      final catSold = inCat.where((i) => !i.isAvailable).length;
      sections.add(
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: softCard(context, radius: 24),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
              color: pc.withValues(alpha: 0.06),
              child: Row(children: [
                Expanded(
                  child: Text('${c.name}  -  ${inCat.length - catSold}/${inCat.length} in stock',
                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                ),
                if (catSold < inCat.length)
                  TextButton.icon(
                    onPressed: () => _run(() => _repo.setManyAvailable(inCat.map((i) => i.id), false)),
                    icon: const Icon(Icons.block_rounded, size: 18),
                    label: Text(wide ? 'Sold out all' : 'All out'),
                    style: TextButton.styleFrom(foregroundColor: t.colorScheme.error),
                  ),
                if (catSold > 0)
                  TextButton.icon(
                    onPressed: () => _run(() => _repo.setManyAvailable(inCat.map((i) => i.id), true)),
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: Text(wide ? 'Restock all' : 'Restock'),
                  ),
              ]),
            ),
            for (var i = 0; i < shown.length; i++) ...[
              if (i > 0) Divider(height: 1, color: t.colorScheme.outlineVariant.withValues(alpha: 0.6)),
              _row(context, shown[i], r.money(shown[i].price), muted, wide),
            ],
          ]),
        ),
      );
    }

    return MaxWidth(
      width: 1240,
      child: ListView(
        padding: EdgeInsets.all(wide ? 28 : 16),
        children: [
          const PageHeader(title: 'Stock', subtitle: 'Ran out of something? Hide it from customers in one tap and bring it back when ready.'),
          LayoutBuilder(builder: (context, c) {
            const gap = 16.0;
            final w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(spacing: gap, runSpacing: gap, children: [for (final k in kpis) SizedBox(width: w, child: k)]);
          }),
          const SizedBox(height: 20),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final f in const ['All', 'In stock', 'Sold out'])
              ChoiceChip(label: Text(f), selected: _filter == f, showCheckmark: false, onSelected: (_) => setState(() => _filter = f)),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _search,
            onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search items',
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
          const SizedBox(height: 16),
          if (items.isEmpty)
            const SizedBox(height: 280, child: EmptyView(icon: Icons.inventory_2_outlined, title: 'No menu items yet', message: 'Add items in Menu and manage their stock here.'))
          else if (sections.isEmpty)
            const SizedBox(height: 240, child: EmptyView(icon: Icons.search_off_rounded, title: 'No items match'))
          else
            ...sections,
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, MenuItem item, String price, Color muted, bool wide) {
    final t = Theme.of(context);
    final out = !item.isAvailable;
    final temporary = item.availableFlag && item.isSoldOutTemporarily;
    final color = !out ? const Color(0xFF16A34A) : (temporary ? const Color(0xFFF59E0B) : t.colorScheme.error);
    final label = !out
        ? 'In stock'
        : temporary
            ? 'Back ${DateFormat(item.soldOutUntil!.difference(DateTime.now()).inHours < 20 ? 'h:mm a' : 'd MMM').format(item.soldOutUntil!)}'
            : 'Sold out';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 20 : 12, vertical: 10),
      child: Row(children: [
        Opacity(opacity: out ? 0.5 : 1, child: SizedBox(width: 52, height: 52, child: NetImage(item.imageUrl, radius: 14))),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, color: out ? muted : null)),
            const SizedBox(height: 2),
            Text(price, style: TextStyle(color: muted, fontSize: 13)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
          child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
        ),
        const SizedBox(width: 6),
        PopupMenuButton<String>(
          tooltip: 'More options',
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (v) {
            switch (v) {
              case 'tomorrow':
                _run(() => _repo.soldOutUntil(item.id, _tomorrow()));
              case 'hour':
                _run(() => _repo.soldOutUntil(item.id, DateTime.now().add(const Duration(hours: 1))));
              case 'restock':
                _run(() => _repo.setAvailable(item.id, true));
            }
          },
          itemBuilder: (_) => [
            if (!out) ...const [
              PopupMenuItem(value: 'hour', child: ListTile(dense: true, leading: Icon(Icons.timer_outlined), title: Text('Sold out for 1 hour'))),
              PopupMenuItem(value: 'tomorrow', child: ListTile(dense: true, leading: Icon(Icons.today_rounded), title: Text('Sold out for today'))),
            ] else
              const PopupMenuItem(value: 'restock', child: ListTile(dense: true, leading: Icon(Icons.restart_alt_rounded), title: Text('Restock now'))),
          ],
        ),
        Switch(
          value: !out,
          onChanged: (v) => _run(() => _repo.setAvailable(item.id, v)),
        ),
      ]),
    );
  }
}
