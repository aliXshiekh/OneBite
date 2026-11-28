import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repos/misc_repos.dart';
import '../tenant/tenant.dart';

class FavoritesController extends ChangeNotifier {
  final _repo = FavoritesRepo();
  StreamSubscription<Set<String>>? _sub;
  String? _key;
  String? _uid;
  Set<String> _ids = {};

  Set<String> get ids => _ids;
  bool isFav(String itemId) => _ids.contains(itemId);

  void bind(String? uid, String? restaurantId) {
    final key = '$uid/$restaurantId';
    if (key == _key) return;
    _key = key;
    _uid = uid;
    _sub?.cancel();
    _ids = {};
    if (uid == null || restaurantId == null || !Tenant.hasId) {
      notifyListeners();
      return;
    }
    _sub = _repo.watchIds(uid).listen((s) {
      _ids = s;
      notifyListeners();
    }, onError: (_) {});
  }

  Future<void> toggle(String itemId) async {
    final uid = _uid;
    if (uid == null) return;
    final add = !_ids.contains(itemId);
    // Optimistic update so the heart responds instantly.
    _ids = add ? {..._ids, itemId} : ({..._ids}..remove(itemId));
    notifyListeners();
    try {
      await _repo.toggle(uid, itemId, add);
    } catch (_) {
      _ids = add ? ({..._ids}..remove(itemId)) : {..._ids, itemId};
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
