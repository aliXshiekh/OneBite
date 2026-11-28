import 'package:cloud_firestore/cloud_firestore.dart';

/// Holds the id of the restaurant the current session works in and builds
/// restaurant-scoped Firestore references.
class Tenant {
  Tenant._();

  static String? _id;
  static final _db = FirebaseFirestore.instance;

  static String get id {
    final v = _id;
    if (v == null) throw StateError('No restaurant selected');
    return v;
  }

  static bool get hasId => _id != null;
  static void set(String? id) => _id = id;

  static DocumentReference<Map<String, dynamic>> get doc =>
      _db.collection('restaurants').doc(id);

  static CollectionReference<Map<String, dynamic>> col(String name) =>
      doc.collection(name);
}
