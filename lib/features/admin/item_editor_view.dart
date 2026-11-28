import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/catalog_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/menu.dart';
import '../../data/repos/menu_repo.dart';
import 'admin_widgets.dart';

/// Create or edit a menu item.
class ItemEditorView extends StatefulWidget {
  const ItemEditorView({super.key, this.item, this.initialCategoryId});
  final MenuItem? item;
  final String? initialCategoryId;

  @override
  State<ItemEditorView> createState() => _ItemEditorViewState();
}

class _ItemEditorViewState extends State<ItemEditorView> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.item?.name ?? '',
  );
  late final TextEditingController _desc = TextEditingController(
    text: widget.item?.description ?? '',
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.item == null ? '' : _fmt(widget.item!.price),
  );
  late final TextEditingController _old = TextEditingController(
    text: (widget.item?.oldPrice ?? 0) > 0 ? _fmt(widget.item!.oldPrice) : '',
  );
  late final TextEditingController _prep = TextEditingController(
    text: widget.item?.prepTime ?? '',
  );
  late String? _category = widget.item?.categoryId ?? widget.initialCategoryId;
  late String _image = widget.item?.imageUrl ?? '';
  late bool _available = widget.item?.availableFlag ?? true;
  late bool _featured = widget.item?.isFeatured ?? false;
  bool _busy = false;

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    for (final c in [_name, _desc, _price, _old, _prep]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    if (_category == null) {
      showToast(context, 'Choose a category', error: true);
      return;
    }
    final price = double.parse(_price.text.trim());
    final old = double.tryParse(_old.text.trim()) ?? 0;
    setState(() => _busy = true);
    try {
      await MenuRepo().saveItem(
        MenuItem(
          id: widget.item?.id ?? '',
          categoryId: _category!,
          name: _name.text.trim(),
          description: _desc.text.trim(),
          price: price,
          oldPrice: old > price ? old : 0,
          prepTime: _prep.text.trim(),
          imageUrl: _image,
          isAvailable: _available,
          soldOutUntil: _available ? widget.item?.soldOutUntil : null,
          isFeatured: _featured,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        showToast(context, 'Could not save the item', error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<CatalogController>().allCategories;
    String? number(String? v, {bool optional = false}) {
      if (optional && (v == null || v.trim().isEmpty)) return null;
      final n = double.tryParse(v?.trim() ?? '');
      return (n == null || n < 0) ? 'Enter a valid amount' : null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'New item' : 'Edit item'),
      ),
      body: MaxWidth(
        width: 720,
        child: Form(
          key: _key,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ImagePickerField(
                label: 'Photo',
                url: _image,
                aspect: 1.5,
                height: 160,
                onChanged: (u) => setState(() => _image = u),
              ),
              const SizedBox(height: 20),
              Field(
                controller: _name,
                label: 'Item name',
                icon: Icons.fastfood_outlined,
                validator: (v) => requiredField(v, 'Name'),
              ),
              DropdownButtonFormField<String>(
                initialValue: cats.any((c) => c.id == _category)
                    ? _category
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final c in cats)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _category = v),
                validator: (v) => v == null ? 'Choose a category' : null,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Field(
                      controller: _price,
                      label: 'Price',
                      icon: Icons.sell_outlined,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Field(
                      controller: _old,
                      label: 'Old price (optional)',
                      icon: Icons.local_offer_outlined,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) => number(v, optional: true),
                    ),
                  ),
                ],
              ),
              Field(
                controller: _prep,
                label: 'Preparation time',
                hint: 'e.g. 15 min',
                icon: Icons.schedule_rounded,
              ),
              Field(
                controller: _desc,
                label: 'Description',
                icon: Icons.notes_rounded,
                maxLines: 4,
              ),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _available,
                      onChanged: (v) => setState(() => _available = v),
                      title: const Text('Available'),
                      subtitle: const Text('Turn off when sold out'),
                    ),
                    const Divider(),
                    SwitchListTile(
                      value: _featured,
                      onChanged: (v) => setState(() => _featured = v),
                      title: const Text('Featured'),
                      subtitle: const Text('Highlight on the home screen'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              BusyButton(label: 'Save item', busy: _busy, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
