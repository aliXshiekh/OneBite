import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/catalog_controller.dart';
import '../../core/state/favorites_controller.dart';
import '../../core/widgets/common.dart';
import 'item_widgets.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<FavoritesController>().ids;
    final items = context.watch<CatalogController>().items.where((i) => ids.contains(i.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: items.isEmpty
          ? const EmptyView(
              icon: Icons.favorite_border_rounded,
              title: 'No favourites yet',
              message: 'Tap the heart on any dish to save it here.')
          : MaxWidth(
              width: 720,
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => ItemRow(items[i]),
              ),
            ),
    );
  }
}
