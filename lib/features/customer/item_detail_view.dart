import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/cart_controller.dart';
import '../../core/state/catalog_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';
import 'item_widgets.dart';

class ItemDetailView extends StatefulWidget {
  const ItemDetailView({super.key, required this.itemId});
  final String itemId;

  @override
  State<ItemDetailView> createState() => _ItemDetailViewState();
}

class _ItemDetailViewState extends State<ItemDetailView> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final item = catalog.itemById(widget.itemId);
    final r = context.watch<TenantController>().restaurant;
    final t = Theme.of(context);

    if (item == null || r == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const EmptyView(
              icon: Icons.search_off_rounded,
              title: 'Item not found',
              message: 'This item is no longer on the menu.'));
    }
    final category = catalog.categoryById(item.categoryId);

    return Scaffold(
      body: MaxWidth(
        width: 720,
        child: Column(children: [
          Expanded(
            child: CustomScrollView(slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: t.colorScheme.surface,
                leading: Padding(
                  padding: const EdgeInsets.all(6),
                  child: CircleAvatar(
                    backgroundColor: t.colorScheme.surface.withValues(alpha: 0.9),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [Padding(padding: const EdgeInsets.only(right: 12), child: FavButton(item.id, size: 42))],
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(tag: 'item_${item.id}', child: NetImage(item.imageUrl)),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (category != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: t.colorScheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text(category.name,
                            style: TextStyle(
                                color: t.colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                    const SizedBox(height: 12),
                    Text(item.name, style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Row(children: [
                      PriceText(item, big: true),
                      const Spacer(),
                      if (item.prepTime.isNotEmpty) ...[
                        Icon(Icons.schedule_rounded, size: 18, color: t.colorScheme.onSurface.withValues(alpha: 0.6)),
                        const SizedBox(width: 4),
                        Text(item.prepTime, style: t.textTheme.bodyMedium),
                      ],
                    ]),
                    const SizedBox(height: 20),
                    Text('Description', style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      item.description.isEmpty ? 'No description provided.' : item.description,
                      style: t.textTheme.bodyMedium?.copyWith(
                          height: 1.5, color: t.colorScheme.onSurface.withValues(alpha: 0.75)),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: BoxDecoration(
                color: t.colorScheme.surface,
                border: Border(top: BorderSide(color: t.colorScheme.outlineVariant)),
              ),
              child: Row(children: [
                Container(
                  decoration: BoxDecoration(
                      color: t.colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    IconButton(
                        onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                        icon: const Icon(Icons.remove_rounded)),
                    SizedBox(
                        width: 26,
                        child: Text('$_qty',
                            textAlign: TextAlign.center,
                            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                    IconButton(
                        onPressed: _qty < 20 ? () => setState(() => _qty++) : null,
                        icon: const Icon(Icons.add_rounded)),
                  ]),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: FilledButton(
                    onPressed: item.isAvailable
                        ? () {
                            context.read<CartController>().add(item, qty: _qty);
                            showToast(context, '${item.name} added to cart');
                            Navigator.pop(context);
                          }
                        : null,
                    child: Text(item.isAvailable
                        ? 'Add to cart  •  ${r.money(item.price * _qty)}'
                        : 'Currently unavailable'),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
