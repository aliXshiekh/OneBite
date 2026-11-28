import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/catalog_controller.dart';
import '../../core/state/inbox_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/models/menu.dart';
import 'assistant_view.dart';
import 'category_view.dart';
import 'item_widgets.dart';
import 'notifications_view.dart';
import 'search_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant!;
    final catalog = context.watch<CatalogController>();
    final unread = context.select<InboxController, int>((i) => i.unread);
    final t = Theme.of(context);

    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1000 ? 4 : width >= 700 ? 3 : 2;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AssistantView())),
        icon: const Icon(Icons.auto_awesome_rounded),
        label: const Text('Ask'),
      ),
      body: SafeArea(
        child: MaxWidth(
          width: 1100,
          child: CustomScrollView(slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                        color: t.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14)),
                    clipBehavior: Clip.antiAlias,
                    child: r.logoUrl.isEmpty
                        ? Icon(Icons.storefront_rounded, color: t.colorScheme.primary)
                        : NetImage(r.logoUrl),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      Row(children: [
                        Icon(Icons.circle, size: 9, color: r.isOpen ? Colors.green : t.colorScheme.error),
                        const SizedBox(width: 5),
                        Text(r.isOpen ? 'Open now' : 'Closed',
                            style: t.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                      ]),
                    ]),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => const NotificationsView())),
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_none_rounded),
                    ),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: GestureDetector(
                  onTap: () =>
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchView())),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: t.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.colorScheme.outlineVariant),
                    ),
                    child: Row(children: [
                      Icon(Icons.search_rounded, color: t.colorScheme.onSurface.withValues(alpha: 0.5)),
                      const SizedBox(width: 10),
                      Text('Search for food…',
                          style: TextStyle(color: t.colorScheme.onSurface.withValues(alpha: 0.5))),
                    ]),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  _InfoChip(Icons.delivery_dining_rounded,
                      r.deliveryFee > 0 ? 'Delivery ${r.money(r.deliveryFee)}' : 'Free delivery'),
                  if (r.minOrder > 0) _InfoChip(Icons.shopping_bag_outlined, 'Min ${r.money(r.minOrder)}'),
                  if (r.address.isNotEmpty) _InfoChip(Icons.place_outlined, r.address),
                ]),
              ),
            ),
            if (!r.isOpen)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: t.colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      Icon(Icons.schedule_rounded, color: t.colorScheme.error),
                      const SizedBox(width: 10),
                      const Expanded(
                          child: Text('We are closed right now. You can browse the menu but cannot place orders.')),
                    ]),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _Banner(r: r)),
            if (catalog.loading)
              const SliverFillRemaining(hasScrollBody: false, child: Loading())
            else if (catalog.error != null)
              SliverFillRemaining(hasScrollBody: false, child: ErrorView(catalog.error))
            else if (catalog.categories.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyView(
                    icon: Icons.restaurant_menu_rounded,
                    title: 'Menu coming soon',
                    message: 'This restaurant has not added any items yet.'),
              )
            else ...[
              SliverToBoxAdapter(child: _Categories(categories: catalog.categories)),
              if (catalog.featured.isNotEmpty)
                _HorizontalSection(title: 'Featured', items: catalog.featured),
              if (catalog.deals.isNotEmpty)
                _HorizontalSection(title: 'Special offers', items: catalog.deals),
              for (final c in catalog.categories)
                if (catalog.itemsIn(c.id).isNotEmpty) ..._categorySection(context, c, catalog, cols),
              const SliverToBoxAdapter(child: SizedBox(height: 90)),
            ],
          ]),
        ),
      ),
    );
  }

  List<Widget> _categorySection(BuildContext context, MenuCategory c, CatalogController catalog, int cols) {
    final items = catalog.itemsIn(c.id);
    final shown = items.take(cols * 2).toList();
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 0),
          child: SectionTitle(
            c.name,
            trailing: TextButton(
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => CategoryView(categoryId: c.id))),
              child: Text(items.length > shown.length ? 'See all (${items.length})' : 'Open'),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.82),
          itemCount: shown.length,
          itemBuilder: (_, i) => ItemCard(shown[i]),
        ),
      ),
    ];
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: t.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: t.colorScheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.labelMedium),
          ),
        ]),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.r});
  final Restaurant r;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final String? headline = r.discountPercent > 0
        ? '${r.discountPercent.toStringAsFixed(0)}% off your order'
        : r.freeDeliveryAbove > 0
            ? 'Free delivery above ${r.money(r.freeDeliveryAbove)}'
            : null;
    final String sub = r.discountPercent > 0 && r.freeDeliveryAbove > 0
        ? 'Plus free delivery above ${r.money(r.freeDeliveryAbove)}'
        : r.tagline.isNotEmpty
            ? r.tagline
            : 'Fresh food, delivered to your door';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Container(
        height: 172,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
              colors: [t.colorScheme.primary, Color.lerp(t.colorScheme.primary, Colors.black, 0.35)!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(fit: StackFit.expand, children: [
          if (r.bannerUrl.isNotEmpty) ...[
            NetImage(r.bannerUrl),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.72), Colors.black.withValues(alpha: 0.05)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(r.name.toUpperCase(),
                  style: t.textTheme.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8), letterSpacing: 1.6, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(headline ?? 'Hungry?',
                  style: t.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(sub, style: t.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.categories});
  final List<MenuCategory> categories;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      height: 124,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (_, i) {
          final c = categories[i];
          return GestureDetector(
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => CategoryView(categoryId: c.id))),
            child: SizedBox(
              width: 78,
              child: Column(children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: t.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: c.imageUrl.isEmpty
                      ? Center(
                          child: Text(c.name.isEmpty ? '?' : c.name[0].toUpperCase(),
                              style: t.textTheme.titleLarge?.copyWith(
                                  color: t.colorScheme.primary, fontWeight: FontWeight.w800)))
                      : NetImage(c.imageUrl),
                ),
                const SizedBox(height: 8),
                Text(c.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.15)),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class _HorizontalSection extends StatelessWidget {
  const _HorizontalSection({required this.title, required this.items});
  final String title;
  final List<MenuItem> items;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: SectionTitle(title),
          ),
          SizedBox(
            height: 230,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (_, i) => SizedBox(width: 176, child: ItemCard(items[i])),
            ),
          ),
        ]),
      );
}
