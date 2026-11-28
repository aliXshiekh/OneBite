import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/tenant/tenant.dart';
import '../models/menu.dart';

class MenuRepo {
  CollectionReference<Map<String, dynamic>> get _cats => Tenant.col('categories');
  CollectionReference<Map<String, dynamic>> get _items => Tenant.col('items');

  Stream<List<MenuCategory>> watchCategories({bool onlyActive = true}) =>
      _cats.snapshots().map((s) {
        final list = s.docs.map(MenuCategory.fromDoc).toList()
          ..sort((a, b) => a.sort.compareTo(b.sort));
        return onlyActive ? list.where((c) => c.isActive).toList() : list;
      });

  Stream<List<MenuItem>> watchItems() => _items.snapshots().map((s) {
        final list = s.docs.map(MenuItem.fromDoc).toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        return list;
      });

  Future<void> saveCategory(MenuCategory c) => c.id.isEmpty
      ? _cats.add(c.toMap())
      : _cats.doc(c.id).set(c.toMap(), SetOptions(merge: true));

  /// Deletes a category together with its items.
  Future<void> deleteCategory(String id) async {
    final items = await _items.where('categoryId', isEqualTo: id).get();
    final batch = FirebaseFirestore.instance.batch();
    for (final d in items.docs) {
      batch.delete(d.reference);
    }
    batch.delete(_cats.doc(id));
    await batch.commit();
  }

  Future<void> saveCategoryOrder(List<MenuCategory> ordered) async {
    final batch = FirebaseFirestore.instance.batch();
    for (var i = 0; i < ordered.length; i++) {
      batch.update(_cats.doc(ordered[i].id), {'sort': i});
    }
    await batch.commit();
  }

  Future<void> saveItem(MenuItem i) => i.id.isEmpty
      ? _items.add(i.toMap())
      : _items.doc(i.id).set(i.toMap(), SetOptions(merge: true));

  Future<void> deleteItem(String id) => _items.doc(id).delete();

  /// Switches an item on or off and clears any temporary sold-out.
  Future<void> setAvailable(String id, bool v) =>
      _items.doc(id).update({'isAvailable': v, 'soldOutUntil': null});

  /// Hides an item until [until] (it comes back automatically).
  Future<void> soldOutUntil(String id, DateTime until) =>
      _items.doc(id).update({'isAvailable': true, 'soldOutUntil': Timestamp.fromDate(until)});

  /// Sets availability for many items at once (e.g. a whole category).
  Future<void> setManyAvailable(Iterable<String> ids, bool v) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final id in ids) {
      batch.update(_items.doc(id), {'isAvailable': v, 'soldOutUntil': null});
    }
    await batch.commit();
  }

  /// Starter menu so a new restaurant can see the app working straight away.
  Future<void> seedSample() async {
    final sample = <String, List<List<Object>>>{
      'Burgers': [
        ['Classic Beef Burger', 'Juicy beef patty, cheddar, lettuce and house sauce.', 650, '15 min'],
        ['Zinger Burger', 'Crispy spicy chicken fillet with creamy mayo.', 580, '15 min'],
      ],
      'Pizza': [
        ['Margherita', 'Tomato, mozzarella and fresh basil.', 900, '20 min'],
        ['Pepperoni Feast', 'Loaded with pepperoni and double cheese.', 1250, '20 min'],
      ],
      'Drinks': [
        ['Fresh Lemonade', 'Cold-pressed lemon with mint.', 220, '5 min'],
        ['Chocolate Shake', 'Thick milkshake with real chocolate.', 380, '8 min'],
      ],
      'Desserts': [
        ['Lava Cake', 'Warm chocolate cake with a molten centre.', 420, '10 min'],
      ],
    };
    final batch = FirebaseFirestore.instance.batch();
    var sort = 0;
    sample.forEach((name, items) {
      final cat = _cats.doc();
      batch.set(cat, MenuCategory(id: '', name: name, sort: sort++).toMap());
      for (final i in items) {
        batch.set(
          _items.doc(),
          MenuItem(
            id: '',
            categoryId: cat.id,
            name: i[0] as String,
            description: i[1] as String,
            price: (i[2] as int).toDouble(),
            prepTime: i[3] as String,
          ).toMap(),
        );
      }
    });
    await batch.commit();
  }
}
