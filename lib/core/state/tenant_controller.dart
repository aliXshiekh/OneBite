import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../brand/app_brand.dart';
import '../brand/build_config.dart';
import '../tenant/restaurant.dart';
import '../tenant/tenant.dart';

/// Which restaurant the app is currently showing. Customers pick one by code or
/// QR; staff are bound to theirs through their user document.
class TenantController extends ChangeNotifier {
  static const _prefKey = 'restaurant_id';
  final _db = FirebaseFirestore.instance;

  Restaurant? _restaurant;
  bool _loading = true;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  Restaurant? get restaurant => _restaurant;
  bool get loading => _loading;
  bool get hasRestaurant => _restaurant != null;

  /// Why a dedicated app could not load its restaurant (shown with a retry).
  String? loadError;

  /// Restore the restaurant chosen on a previous launch.
  Future<void> restore() async {
    try {
      final p = await SharedPreferences.getInstance();
      final id = BuildConfig.isDedicated ? null : p.getString(_prefKey);
      if (id != null) await _listen(id);
    } catch (_) {}
    if (BuildConfig.isDedicated) await loadDedicated(notify: false);
    _loading = false;
    notifyListeners();
  }

  /// Dedicated builds always open their own restaurant.
  Future<void> loadDedicated({bool notify = true}) async {
    if (!BuildConfig.isDedicated) return;
    loadError = await joinByCode(BuildConfig.dedicatedCode);
    if (notify) notifyListeners();
  }

  /// Staff accounts are pinned to their restaurant (not remembered in prefs).
  Future<void> bindStaff(String restaurantId) async {
    await _listen(restaurantId);
    notifyListeners();
  }

  /// Extracts a code from raw input: `KFC123`, `onebite://r/KFC123`,
  /// or `https://host/r/KFC123`.
  static String parseCode(String raw) {
    var s = raw.trim();
    final uri = Uri.tryParse(s);
    if (uri != null && uri.pathSegments.isNotEmpty && s.contains('/')) {
      s = uri.pathSegments.last;
      if (uri.host.isNotEmpty &&
          uri.pathSegments.length == 1 &&
          AppBrand.acceptedSchemes.contains(uri.scheme)) {
        s = uri.pathSegments.first;
      }
    }
    return s.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  }

  /// Returns an error message, or null on success.
  Future<String?> joinByCode(String raw) async {
    final code = parseCode(raw);
    if (code.length < 3) return 'Enter a valid restaurant code';
    try {
      final c = await _db.collection('restaurantCodes').doc(code).get();
      final id = c.data()?['restaurantId'] as String?;
      if (id == null) return 'No restaurant found for "$code"';
      final snap = await _db.collection('restaurants').doc(id).get();
      if (!snap.exists) return 'No restaurant found for "$code"';
      final r = Restaurant.fromMap(snap.id, snap.data()!);
      if (!r.isActive) return 'This restaurant is currently unavailable';
      final p = await SharedPreferences.getInstance();
      await p.setString(_prefKey, id);
      await _listen(id);
      notifyListeners();
      return null;
    } on FirebaseException catch (e) {
      return e.code == 'unavailable'
          ? 'No internet connection'
          : 'Could not load restaurant (${e.code})';
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  /// Public list of active restaurants for the picker (branding only).
  Future<List<Restaurant>> directory() async {
    final q = await _db
        .collection('restaurants')
        .where('isActive', isEqualTo: true)
        .limit(200)
        .get();
    return q.docs.map((d) => Restaurant.fromMap(d.id, d.data())).toList()
      ..sort((a, b) {
        if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
  }

  /// Choose a restaurant picked from the directory.
  Future<void> joinRestaurant(Restaurant r) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_prefKey, r.id);
    } catch (_) {}
    await _listen(r.id);
    notifyListeners();
  }

  Future<void> leave() async {
    if (BuildConfig.isDedicated) return;
    await _sub?.cancel();
    _sub = null;
    _restaurant = null;
    Tenant.set(null);
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_prefKey);
    } catch (_) {}
    notifyListeners();
  }

  /// Super admins enter a restaurant to manage it.
  Future<void> enter(String id) async {
    await _listen(id);
    notifyListeners();
  }

  Future<void> _listen(String id) async {
    await _sub?.cancel();
    Tenant.set(id);
    final first = Completer<void>();
    _sub = _db
        .collection('restaurants')
        .doc(id)
        .snapshots()
        .listen(
          (s) {
            if (!s.exists) {
              _restaurant = null;
              Tenant.set(null);
            } else {
              _restaurant = Restaurant.fromMap(s.id, s.data()!);
            }
            if (!first.isCompleted) first.complete();
            notifyListeners();
          },
          onError: (_) {
            if (!first.isCompleted) first.complete();
          },
        );
    await first.future.timeout(const Duration(seconds: 12), onTimeout: () {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
