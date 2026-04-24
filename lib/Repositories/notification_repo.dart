import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Models/NotificationModel.dart';

class NotificationRepo {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser?.uid ?? '';

  // Stream notifications for the logged-in user
  Stream<List<NotificationModel>> getNotifications() {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  // Save a notification to a specific user's inbox
  Future<void> saveNotification(String targetUid, NotificationModel notification) async {
    await _firestore
        .collection('users')
        .doc(targetUid)
        .collection('notifications')
        .add(notification.toMap());
  }

  // Mark a specific notification as read
  Future<void> markAsRead(String notificationId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }
  Future<void> markAllAsRead() async {
    String uid = _auth.currentUser?.uid ?? '';
    var docs = await _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .get();

    for (var doc in docs.docs) {
      await doc.reference.update({'isRead': true});
    }
  }

}
