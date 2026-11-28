import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/menu.dart';
import '../../data/models/order.dart';
import '../../data/models/promo.dart';

/// Shopping cart for the current restaurant, remembered between launches.
class CartController extends ChangeNotifier {
  String? _rid;
  List<CartLine> _lines = [];
  Promo? _promo;

  /// Promo code the customer applied (kept until the order is placed).
  Promo? get promo => _promo;

  void applyPromo(Promo? p) {
    _promo = p;
    notifyListeners();
  }

  List<CartLine> get lines => List.unmodifiable(_lines);
  int get count => _lines.fold(0, (s, l) => s + l.qty);
  double get subtotal => _lines.fold(0.0, (s, l) => s + l.total);
  bool get isEmpty => _lines.isEmpty;

  int qtyOf(String itemId) {
    for (final l in _lines) {
      if (l.itemId == itemId) return l.qty;
    }
    return 0;
  }

  /// Loads the cart saved for [restaurantId] (called when the restaurant changes).
  Future<void> bind(String? restaurantId) async {
    if (restaurantId == _rid) return;
    _rid = restaurantId;
    _lines = [];
    _promo = null;
    if (restaurantId != null) {
      try {
        final p = await SharedPreferences.getInstance();
        final raw = p.getString('cart_$restaurantId');
        if (raw != null) {
          _lines = (jsonDecode(raw) as List)
              .map((e) => CartLine.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
      } catch (_) {}
    }
    notifyListeners();
  }

  void add(MenuItem item, {int qty = 1}) {
    final i = _lines.indexWhere((l) => l.itemId == item.id);
    if (i >= 0) {
      _lines[i] = _lines[i].withQty(_lines[i].qty + qty);
    } else {
      _lines.add(
        CartLine(
          itemId: item.id,
          name: item.name,
          price: item.price,
          qty: qty,
          imageUrl: item.imageUrl,
        ),
      );
    }
    _changed();
  }

  void setQty(String itemId, int qty) {
    final i = _lines.indexWhere((l) => l.itemId == itemId);
    if (i < 0) return;
    if (qty <= 0) {
      _lines.removeAt(i);
    } else {
      _lines[i] = _lines[i].withQty(qty);
    }
    _changed();
  }

  void clear() {
    _lines = [];
    _promo = null;
    _changed();
  }

  /// Re-prices lines from the live menu and drops items that are gone or
  /// unavailable. Returns the names that were removed.
  List<String> reconcile(List<MenuItem> menu) {
    final byId = {for (final m in menu) m.id: m};
    final removed = <String>[];
    final next = <CartLine>[];
    for (final l in _lines) {
      final m = byId[l.itemId];
      if (m == null || !m.isAvailable) {
        removed.add(l.name);
      } else {
        next.add(
          CartLine(
            itemId: m.id,
            name: m.name,
            price: m.price,
            qty: l.qty,
            imageUrl: m.imageUrl,
          ),
        );
      }
    }
    if (removed.isNotEmpty || next.length != _lines.length) {
      _lines = next;
      _changed();
    }
    return removed;
  }

  void _changed() {
    notifyListeners();
    final rid = _rid;
    if (rid == null) return;
    _persist(rid);
  }

  Future<void> _persist(String rid) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
        'cart_$rid',
        jsonEncode(_lines.map((l) => l.toMap()).toList()),
      );
    } catch (_) {}
  }
}
