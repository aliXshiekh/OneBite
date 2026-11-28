import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/menu.dart';
import '../../data/repos/menu_repo.dart';
import '../tenant/tenant.dart';

/// Live menu (categories + items) of the current restaurant, shared by screens.
/// Includes inactive categories and unavailable items; use the getters to
/// get what customers should see.
class CatalogController extends ChangeNotifier {
  final _repo = MenuRepo();
  StreamSubscription<List<MenuCategory>>? _catSub;
  StreamSubscription<List<MenuItem>>? _itemSub;
  String? _boundTo;

  List<MenuCategory> _all = const [];
  List<MenuItem> _items = const [];
  bool _loading = true;
  Object? _error;

  bool get loading => _loading;
  Object? get error => _error;

  List<MenuCategory> get allCategories => _all;
  List<MenuItem> get allItems => _items;

  /// Categories customers can see.
  List<MenuCategory> get categories => _all.where((c) => c.isActive).toList();

  /// Items customers can see (their category is active).
  List<MenuItem> get items {
    final active = categories.map((c) => c.id).toSet();
    return _items.where((i) => active.contains(i.categoryId)).toList();
  }

  List<MenuItem> itemsIn(String categoryId) =>
      items.where((i) => i.categoryId == categoryId).toList();

  List<MenuItem> get featured =>
      items.where((i) => i.isFeatured && i.isAvailable).toList();

  List<MenuItem> get deals =>
      items.where((i) => i.onSale && i.isAvailable).toList();

  MenuItem? itemById(String id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  MenuCategory? categoryById(String id) {
    for (final c in _all) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<MenuItem> search(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return const [];
    return items
        .where(
          (i) =>
              i.name.toLowerCase().contains(s) ||
              i.description.toLowerCase().contains(s),
        )
        .toList();
  }

  /// Subscribes to the menu of [restaurantId]; no-op if already bound.
  void bind(String? restaurantId) {
    if (restaurantId == _boundTo) return;
    _boundTo = restaurantId;
    _catSub?.cancel();
    _itemSub?.cancel();
    _all = const [];
    _items = const [];
    _error = null;
    _loading = restaurantId != null;
    if (restaurantId == null || !Tenant.hasId) {
      notifyListeners();
      return;
    }
    var gotCats = false, gotItems = false;
    void done() {
      if (gotCats && gotItems) _loading = false;
      notifyListeners();
    }

    _catSub = _repo
        .watchCategories(onlyActive: false)
        .listen(
          (c) {
            _all = c;
            gotCats = true;
            done();
          },
          onError: (Object e) {
            _error = e;
            _loading = false;
            notifyListeners();
          },
        );
    _itemSub = _repo.watchItems().listen(
      (i) {
        _items = i;
        gotItems = true;
        done();
      },
      onError: (Object e) {
        _error = e;
        _loading = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _catSub?.cancel();
    _itemSub?.cancel();
    super.dispose();
  }
}
