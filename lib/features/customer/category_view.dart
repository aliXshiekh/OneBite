import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/catalog_controller.dart';
import '../../core/widgets/common.dart';
import 'item_widgets.dart';

class CategoryView extends StatelessWidget {
  const CategoryView({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final category = catalog.categoryById(categoryId);
    final items = catalog.itemsIn(categoryId);
    return Scaffold(
      appBar: AppBar(title: Text(category?.name ?? 'Menu')),
      body: catalog.loading
          ? const Loading()
          : items.isEmpty
              ? const EmptyView(
                  icon: Icons.restaurant_menu_rounded,
                  title: 'Nothing here yet',
                  message: 'No items have been added to this category.')
              : MaxWidth(
                  width: 760,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => ItemRow(items[i]),
                  ),
                ),
    );
  }
}
