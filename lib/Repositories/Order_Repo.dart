import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:onebite/Models/OrderModel.dart';

import '../Models/NotificationModel.dart';
import '../Services/notification_service.dart';
import 'notification_repo.dart';

class OrderRepo {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final String _collection = 'orders';

  String? get currentUserId => _auth.currentUser?.uid;

  //save order
  Future<bool> placeOrder(OrderModel order) async {
    try {
      await _firestore.collection(_collection).add(order.toJson());

      // 🔔 Send "Order Placed" push notification to the user
      final String? uid = order.userId;
      if (uid != null && uid.isNotEmpty) {
        // Build item summary e.g. "Pepperoni Pizza, Coke, Garlic Bread"
        final String itemSummary = order.items
            .map((item) => item['name'] ?? 'Item')
            .join(', ');

        const String title = '🎉 Order Placed Successfully!';
        final String body =
            'Your order of $itemSummary has been placed. '
            'Estimated delivery time is ~30 minutes. Sit tight!';

        // Save to in-app notifications
        await NotificationRepo().saveNotification(
          uid,
          NotificationModel(
            id: '',
            title: title,
            body: body,
            timestamp: DateTime.now(),
            type: 'OrderPlaced',
          ),
        );

        // Send real push banner
        final userDoc =
            await _firestore.collection('users').doc(uid).get();
        final String? fcmToken = userDoc.data()?['fcmToken'];
        if (fcmToken != null && fcmToken.isNotEmpty) {
          await NotificationService().sendPushNotification(
              fcmToken, title, body);
        }
      }

      return true;
    } catch (e) {
      print('repo error $e');
      return false;
    }
  }

  // get user active orders
  Stream<List<OrderModel>> getUserActiveOrders() {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: currentUserId)
        .where('isDelivered', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  // get user completed orders
  Stream<List<OrderModel>> getUserCompletedOrders() {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: currentUserId)
        .where('isDelivered', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  //get all new orders (OrderPlaced or pending)
  Stream<List<OrderModel>> getNewOrders() {
    return _firestore
        .collection(_collection)
        .where('isDelivered', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
        .where((order) => order.status == 'OrderPlaced' || order.status == 'pending')
        .toList()
    );
  }

  //get all preparing orders
  Stream<List<OrderModel>> getPreparingOrders() {
    return _firestore
        .collection(_collection)
        .where('isDelivered', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
        .where((order) => order.status == 'BeingPrepared' || order.status == 'preparing')
        .toList()
    );
  }

  //get all completed orders
  Stream<List<OrderModel>> getCompletedOrders() {
    return _firestore
        .collection(_collection)
        .where('isDelivered', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
        .toList()
    );
  }
  // get today's orders
  Stream<List<OrderModel>> getTodaysOrders() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(Duration(days: 1));

    return _firestore
        .collection(_collection)
        .where('createdAt', isGreaterThanOrEqualTo: startOfDay.toIso8601String())
        .where('createdAt', isLessThan: endOfDay.toIso8601String())
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
        .toList());
  }

  // update order status


  Future<bool> updateOrderStatus(
      String orderId,
      String status, {
        String? deliveryPersonName,
        String? deliveryPersonPhone,
        String? deliveryPersonId,
      }) async {
    try {
      // A. First, we need to get the order details to find the User's ID
      final orderDoc = await _firestore.collection(_collection).doc(orderId).get();
      if (!orderDoc.exists) return false;

      final String targetUserId = orderDoc.data()?['userId'] ?? '';

      // B. Prepare the update data (your existing logic)
      final Map<String, dynamic> updateData = {
        'status': status,
        'isDelivered': status == 'OrderDelivered',
      };

      if (deliveryPersonName != null) updateData['deliveryPersonName'] = deliveryPersonName;
      if (deliveryPersonPhone != null) updateData['deliveryPersonPhone'] = deliveryPersonPhone;
      if (deliveryPersonId != null) updateData['deliveryPersonId'] = deliveryPersonId;

      // C. Perform the update in Firestore
      await _firestore.collection(_collection).doc(orderId).update(updateData);

      // D. 🔔 Trigger the Auto-Notification
      String title = "Order Update";
      String body = "Your order status has changed to $status";

      if (status == 'BeingPrepared' || status == 'preparing') {
        title = "Chef is Cooking! 🍳";
        body = "Your order is now being prepared in the kitchen.";
      } else if (status == 'OrderDelivered' || status == 'completed') {
        title = "Order Delivered! 🛵";
        body = "Your delicious food has been delivered. Enjoy your meal!";
      } else if (status == 'OutForDelivery') {
        title = "Out for Delivery! 🛵";
        body = "Your rider ${deliveryPersonName ?? ''} is on the way with your food. You can chat with them in the app!";
      }

      // Save it to the user's notification history
      await NotificationRepo().saveNotification(
          targetUserId,
          NotificationModel(
            id: '',
            title: title,
            body: body,
            timestamp: DateTime.now(),
            type: 'StatusUpdate',
          )
      );

      // 🚀 Trigger the REAL Push Notification (Vibration/Banner)
      final userDoc = await _firestore.collection('users').doc(targetUserId).get();
      final String? userFcmToken = userDoc.data()?['fcmToken'];

      if (userFcmToken != null && userFcmToken.isNotEmpty) {
        await NotificationService().sendPushNotification(userFcmToken, title, body);
      }

      return true;
    } catch (e) {
      print("Error updating status & notifying: $e");
      return false;
    }
  }


  // get today's completed orders
  Stream<List<OrderModel>> getTodaysCompletedOrders() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _firestore
        .collection(_collection)
        .where('createdAt', isGreaterThanOrEqualTo: startOfDay.toIso8601String())
        .where('createdAt', isLessThan: endOfDay.toIso8601String())
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
    // Filter locally: Only keep orders that are actually delivered/completed
        .where((order) => order.isDelivered == true)
        .toList()
    );
  }

  // get active assigned orders for a specific rider
  Stream<List<OrderModel>> getRiderActiveOrders(String riderId) {
    return _firestore
        .collection(_collection)
        .where('deliveryPersonId', isEqualTo: riderId)
        .where('isDelivered', isEqualTo: false)
        .where('status', isEqualTo: 'OutForDelivery')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
        .toList()
    );
  }

  // get orders for a specific rider
  Stream<List<OrderModel>> getRiderCompletedOrders(String riderId) {
    return _firestore
        .collection(_collection)
        .where('deliveryPersonId', isEqualTo: riderId)
        .where('isDelivered', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
        .toList()
    );
  }

}
