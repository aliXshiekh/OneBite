import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/tenant/tenant.dart';
import '../models/promo.dart';

class PromoRepo {
  CollectionReference<Map<String, dynamic>> get _promos => Tenant.col('promos');

  static String normalize(String code) => code.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

  /// Every code of the restaurant (owner screen).
  Stream<List<Promo>> watchAll() => _promos.snapshots().map((s) {
        final list = s.docs.map(Promo.fromDoc).toList()
          ..sort((a, b) {
            final ta = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final tb = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return tb.compareTo(ta);
          });
        return list;
      });

  /// Looks one code up (customers can read a code only if they know it).
  Future<Promo?> find(String code) async {
    final id = normalize(code);
    if (id.isEmpty) return null;
    final d = await _promos.doc(id).get();
    return d.exists ? Promo.fromDoc(d) : null;
  }

  Future<bool> exists(String code) async => (await _promos.doc(normalize(code)).get()).exists;

  /// Creates a new code (fails if it exists) or updates an existing one.
  Future<void> save(Promo p, {required bool isNew}) {
    final ref = _promos.doc(normalize(p.code));
    final data = p.toEditableMap();
    if (isNew) {
      return ref.set({...data, 'usedCount': 0, 'createdAt': FieldValue.serverTimestamp()});
    }
    return ref.update(data);
  }

  Future<void> setActive(String code, bool v) => _promos.doc(code).update({'isActive': v});

  Future<void> delete(String code) => _promos.doc(code).delete();
}
