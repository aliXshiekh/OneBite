import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/tenant/restaurant.dart';
import '../../core/tenant/tenant.dart';
import '../models/chat.dart';
import '../models/user.dart';

/// Chat between the people attached to one order (customer, rider, restaurant).
class ChatRepo {
  CollectionReference<Map<String, dynamic>> _messages(String orderId) =>
      Tenant.col('orders').doc(orderId).collection('messages');

  Stream<List<ChatMessage>> watch(String orderId) => _messages(orderId)
      .orderBy('sentAt')
      .snapshots()
      .map((s) => s.docs.map(ChatMessage.fromDoc).toList());

  Future<void> send(String orderId, String senderId, String text) => _messages(orderId).add({
        'senderId': senderId,
        'text': text.trim(),
        'sentAt': FieldValue.serverTimestamp(),
      });
}

class NotificationRepo {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  Stream<List<AppNotification>> watch(String uid) => _col(uid)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => s.docs.map(AppNotification.fromDoc).toList());

  Future<void> markRead(String uid, String id) => _col(uid).doc(id).update({'isRead': true});

  Future<void> markAllRead(String uid) async {
    final unread = await _col(uid).where('isRead', isEqualTo: false).get();
    final batch = _db.batch();
    for (final d in unread.docs) {
      batch.update(d.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> clear(String uid) async {
    final all = await _col(uid).get();
    final batch = _db.batch();
    for (final d in all.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }
}

/// Favourite menu items of a customer, per restaurant.
class FavoritesRepo {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  Stream<Set<String>> watchIds(String uid) => _col(uid)
      .where('restaurantId', isEqualTo: Tenant.id)
      .snapshots()
      .map((s) => s.docs.map((d) => d.data()['itemId'] as String).toSet());

  Future<void> toggle(String uid, String itemId, bool add) {
    final ref = _col(uid).doc('${Tenant.id}_$itemId');
    return add
        ? ref.set({'restaurantId': Tenant.id, 'itemId': itemId, 'addedAt': FieldValue.serverTimestamp()})
        : ref.delete();
  }
}

class Rider {
  const Rider({required this.phone, required this.name, required this.uid, required this.isActive});
  final String phone;
  final String name;
  final String uid;
  final bool isActive;

  /// A rider can be assigned once they have signed in at least once.
  bool get canDeliver => isActive && uid.isNotEmpty;
}

/// Riders are added by the restaurant by phone number, then sign in with an OTP.
class RiderRepo {
  final _db = FirebaseFirestore.instance;

  Stream<List<Rider>> watch() => _db
      .collection('riderPhones')
      .where('restaurantId', isEqualTo: Tenant.id)
      .snapshots()
      .map((s) => s.docs
          .map((d) => Rider(
                phone: d.id,
                name: (d.data()['name'] ?? '') as String,
                uid: (d.data()['uid'] ?? '') as String,
                isActive: (d.data()['isActive'] ?? true) as bool,
              ))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name)));

  Future<void> add(String phone, String name) => _db.collection('riderPhones').doc(phone).set({
        'restaurantId': Tenant.id,
        'name': name,
        'isActive': true,
        'uid': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> setActive(String phone, bool v) =>
      _db.collection('riderPhones').doc(phone).update({'isActive': v});

  Future<void> remove(String phone) => _db.collection('riderPhones').doc(phone).delete();
}

class RestaurantRepo {
  final _db = FirebaseFirestore.instance;

  Future<void> updateSettings(String id, Map<String, dynamic> data) =>
      _db.collection('restaurants').doc(id).update(data);

  Stream<List<Restaurant>> watchAll() => _db
      .collection('restaurants')
      .snapshots()
      .map((s) => s.docs.map((d) => Restaurant.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => a.name.compareTo(b.name)));

  Future<bool> codeTaken(String code) async =>
      (await _db.collection('restaurantCodes').doc(code).get()).exists;

  /// Creates a restaurant and reserves its code. Returns the new id.
  Future<String> create(Restaurant r, String ownerUid) async {
    final ref = _db.collection('restaurants').doc();
    final batch = _db.batch();
    batch.set(ref, r.copyWith(ownerUid: ownerUid).toMap()..['createdAt'] = FieldValue.serverTimestamp());
    batch.set(_db.collection('restaurantCodes').doc(r.code), {'restaurantId': ref.id});
    await batch.commit();
    return ref.id;
  }

  Future<void> setActive(String id, bool v) =>
      _db.collection('restaurants').doc(id).update({'isActive': v});

  /// Gives an existing or new user the owner (admin) role for a restaurant.
  Future<void> assignOwner(String uid, String restaurantId, String name, String email) =>
      _db.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'role': 'admin',
        'restaurantId': restaurantId,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  /// Staff (admin) users of a restaurant.
  Stream<List<AppUser>> watchStaff(String restaurantId) => _db
      .collection('users')
      .where('restaurantId', isEqualTo: restaurantId)
      .snapshots()
      .map((s) => s.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList());
}
