import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/cart_controller.dart';
import '../../core/state/favorites_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/menu.dart';
import 'item_detail_view.dart';

void openItem(BuildContext context, MenuItem item) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => ItemDetailView(itemId: item.id)));

class FavButton extends StatelessWidget {
  const FavButton(this.itemId, {super.key, this.size = 38});
  final String itemId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fav = context.select<FavoritesController, bool>((f) => f.isFav(itemId));
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.read<FavoritesController>().toggle(itemId),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: size * 0.55, color: fav ? Colors.redAccent : scheme.onSurface.withValues(alpha: 0.7)),
        ),
      ),
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText(this.item, {super.key, this.big = false});
  final MenuItem item;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
      Text(r.money(item.price),
          style: (big ? t.textTheme.titleLarge : t.textTheme.titleSmall)
              ?.copyWith(fontWeight: FontWeight.w800, color: t.colorScheme.primary)),
      if (item.onSale) ...[
        Text(r.money(item.oldPrice),
            style: t.textTheme.bodySmall?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: t.colorScheme.onSurface.withValues(alpha: 0.5))),
      ],
    ]);
  }
}

/// Quick add / stepper used on cards and lists.
class AddControl extends StatelessWidget {
  const AddControl(this.item, {super.key});
  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final qty = context.select<CartController, int>((c) => c.qtyOf(item.id));
    final cart = context.read<CartController>();
    final t = Theme.of(context);
    if (!item.isAvailable) {
      return Text('Sold out',
          style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.error, fontWeight: FontWeight.w700));
    }
    if (qty == 0) {
      return Material(
        color: t.colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => cart.add(item),
          child: SizedBox(
              width: 38, height: 38, child: Icon(Icons.add_rounded, color: t.colorScheme.onPrimary)),
        ),
      );
    }
    Widget btn(IconData i, VoidCallback f) => InkWell(
          onTap: f,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(width: 32, height: 34, child: Icon(i, size: 18, color: t.colorScheme.primary)),
        );
    return Container(
      decoration: BoxDecoration(
          color: t.colorScheme.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        btn(Icons.remove_rounded, () => cart.setQty(item.id, qty - 1)),
        Text('$qty', style: const TextStyle(fontWeight: FontWeight.w800)),
        btn(Icons.add_rounded, () => cart.setQty(item.id, qty + 1)),
      ]),
    );
  }
}

class ItemCard extends StatelessWidget {
  const ItemCard(this.item, {super.key});
  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return GestureDetector(
      onTap: () => openItem(context, item),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Opacity(
          opacity: item.isAvailable ? 1 : 0.55,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Stack(fit: StackFit.expand, children: [
                Hero(tag: 'item_${item.id}', child: NetImage(item.imageUrl)),
                Positioned(top: 8, right: 8, child: FavButton(item.id)),
                Positioned(bottom: 8, right: 8, child: AddControl(item)),
                if (item.onSale)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: t.colorScheme.error, borderRadius: BorderRadius.circular(8)),
                      child: Text(
                          '${(((item.oldPrice - item.price) / item.oldPrice) * 100).round()}% OFF',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                PriceText(item),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Horizontal list row used in search, favourites and category lists.
class ItemRow extends StatelessWidget {
  const ItemRow(this.item, {super.key});
  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return GestureDetector(
      onTap: () => openItem(context, item),
      child: Card(
        child: Opacity(
          opacity: item.isAvailable ? 1 : 0.55,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              SizedBox(
                width: 84,
                height: 84,
                child: Hero(tag: 'item_${item.id}', child: NetImage(item.imageUrl, radius: 14)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  if (item.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.bodySmall
                              ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                    ),
                  const SizedBox(height: 6),
                  PriceText(item),
                ]),
              ),
              const SizedBox(width: 8),
              Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                FavButton(item.id, size: 32),
                const SizedBox(height: 14),
                AddControl(item),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
