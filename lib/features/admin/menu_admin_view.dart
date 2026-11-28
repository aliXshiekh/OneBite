import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/catalog_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/menu.dart';
import '../../data/repos/menu_repo.dart';
import 'admin_ui.dart';
import 'admin_widgets.dart';
import 'item_editor_view.dart';

/// Categories of the restaurant. Admins can add, edit, hide, reorder and delete
/// them, and open a category to manage its items.
class MenuAdminView extends StatefulWidget {
  const MenuAdminView({super.key});

  @override
  State<MenuAdminView> createState() => _MenuAdminViewState();
}

class _MenuAdminViewState extends State<MenuAdminView> {
  final _repo = MenuRepo();
  bool _seeding = false;

  Future<void> _guard(
    Future<void> Function() job, [
    String error = 'Something went wrong',
  ]) async {
    try {
      await job();
    } catch (_) {
      if (mounted) showToast(context, error, error: true);
    }
  }

  Future<void> _editCategory([MenuCategory? c]) async {
    final result = await showDialog<MenuCategory>(
      context: context,
      builder: (_) => _CategoryDialog(
        initial: c,
        nextSort: context.read<CatalogController>().allCategories.length,
      ),
    );
    if (result != null) {
      await _guard(
        () => _repo.saveCategory(result),
        'Could not save the category',
      );
    }
  }

  Future<void> _delete(MenuCategory c, int itemCount) async {
    final ok = await confirm(
      context,
      'Delete "${c.name}"?',
      itemCount == 0
          ? 'This category will be removed.'
          : 'This also deletes its $itemCount item${itemCount == 1 ? '' : 's'}.',
      action: 'Delete',
      danger: true,
    );
    if (ok)
      await _guard(
        () => _repo.deleteCategory(c.id),
        'Could not delete the category',
      );
  }

  Future<void> _move(List<MenuCategory> cats, int from, int to) async {
    if (to < 0 || to >= cats.length) return;
    final list = [...cats];
    final c = list.removeAt(from);
    list.insert(to, c);
    await _guard(() => _repo.saveCategoryOrder(list), 'Could not reorder');
  }

  Future<void> _seed() async {
    setState(() => _seeding = true);
    await _guard(_repo.seedSample, 'Could not add the sample menu');
    if (mounted) setState(() => _seeding = false);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final t = Theme.of(context);

    if (catalog.error != null) return ErrorView(catalog.error);
    if (catalog.loading) return const Loading();
    final cats = catalog.allCategories;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editCategory(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add category'),
      ),
      body: cats.isEmpty
          ? EmptyView(
              icon: Icons.restaurant_menu_rounded,
              title: 'Build your menu',
              message:
                  'Start by adding a category such as Burgers or Drinks, then add items inside it.',
              action: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(220, 50),
                    ),
                    onPressed: () => _editCategory(),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add first category'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _seeding ? null : _seed,
                    child: Text(_seeding ? 'Adding…' : 'Or load a sample menu'),
                  ),
                ],
              ),
            )
          : MaxWidth(
              width: 1240,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 100),
                itemCount: cats.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, idx) {
                  if (idx == 0) {
                    return PageHeader(
                      title: 'Menu',
                      subtitle:
                          '${cats.length} categories - ${catalog.allItems.length} products. Tap a category to manage its products.',
                    );
                  }
                  final i = idx - 1;
                  final c = cats[i];
                  final count = catalog.allItems
                      .where((x) => x.categoryId == c.id)
                      .length;
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CategoryItemsAdminView(categoryId: c.id),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: t.colorScheme.primary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: c.imageUrl.isEmpty
                                  ? Icon(
                                      Icons.category_rounded,
                                      color: t.colorScheme.primary,
                                    )
                                  : NetImage(c.imageUrl),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.name,
                                    style: t.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '$count item${count == 1 ? '' : 's'}${c.isActive ? '' : ' • Hidden'}',
                                    style: t.textTheme.bodySmall?.copyWith(
                                      color: c.isActive
                                          ? t.colorScheme.onSurface.withValues(
                                              alpha: 0.6,
                                            )
                                          : t.colorScheme.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Move up',
                              onPressed: i == 0
                                  ? null
                                  : () => _move(cats, i, i - 1),
                              icon: const Icon(
                                Icons.arrow_upward_rounded,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Move down',
                              onPressed: i == cats.length - 1
                                  ? null
                                  : () => _move(cats, i, i + 1),
                              icon: const Icon(
                                Icons.arrow_downward_rounded,
                                size: 20,
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'edit') _editCategory(c);
                                if (v == 'delete') _delete(c, count);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.initial, required this.nextSort});
  final MenuCategory? initial;
  final int nextSort;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name ?? '',
  );
  late String _image = widget.initial?.imageUrl ?? '';
  late bool _active = widget.initial?.isActive ?? true;
  final _key = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'New category' : 'Edit category'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Field(
                  controller: _name,
                  label: 'Category name',
                  hint: 'e.g. Burgers',
                  icon: Icons.category_outlined,
                  validator: (v) => requiredField(v, 'Name'),
                ),
                ImagePickerField(
                  label: 'Image (optional)',
                  url: _image,
                  onChanged: (u) => setState(() => _image = u),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                  title: const Text('Visible to customers'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: () {
            if (!_key.currentState!.validate()) return;
            Navigator.pop(
              context,
              MenuCategory(
                id: widget.initial?.id ?? '',
                name: _name.text.trim(),
                imageUrl: _image,
                sort: widget.initial?.sort ?? widget.nextSort,
                isActive: _active,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// Items inside one category.
class CategoryItemsAdminView extends StatelessWidget {
  const CategoryItemsAdminView({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    final r = context.watch<TenantController>().restaurant!;
    final cat = catalog.categoryById(categoryId);
    final items = catalog.allItems
        .where((i) => i.categoryId == categoryId)
        .toList();
    final t = Theme.of(context);
    final repo = MenuRepo();

    return Scaffold(
      appBar: AppBar(title: Text(cat?.name ?? 'Items')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ItemEditorView(initialCategoryId: categoryId),
          ),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add item'),
      ),
      body: items.isEmpty
          ? const EmptyView(
              icon: Icons.fastfood_outlined,
              title: 'No items yet',
              message:
                  'Tap "Add item" to list your first product in this category.',
            )
          : MaxWidth(
              width: 1240,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final item = items[i];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ItemEditorView(item: item),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 68,
                              height: 68,
                              child: NetImage(item.imageUrl, radius: 14),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    r.money(item.price),
                                    style: TextStyle(
                                      color: t.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    item.isAvailable ? 'Available' : 'Sold out',
                                    style: t.textTheme.bodySmall?.copyWith(
                                      color: item.isAvailable
                                          ? Colors.green
                                          : t.colorScheme.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: item.isAvailable,
                              onChanged: (v) async {
                                try {
                                  await repo.setAvailable(item.id, v);
                                } catch (_) {
                                  if (context.mounted)
                                    showToast(
                                      context,
                                      'Could not update',
                                      error: true,
                                    );
                                }
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: t.colorScheme.error,
                              ),
                              onPressed: () async {
                                if (await confirm(
                                  context,
                                  'Delete "${item.name}"?',
                                  'This removes the item from the menu.',
                                  action: 'Delete',
                                  danger: true,
                                )) {
                                  try {
                                    await repo.deleteItem(item.id);
                                  } catch (_) {
                                    if (context.mounted)
                                      showToast(
                                        context,
                                        'Could not delete',
                                        error: true,
                                      );
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
