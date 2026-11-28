import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/tenant/tenant.dart';
import '../models/order.dart';

class OrderRepo {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _orders => Tenant.col('orders');

  Future<String> place(AppOrder order) async {
    if (order.promoCode.isEmpty) {
      final ref = await _orders.add(order.toCreateMap());
      return ref.id;
    }
    // Create the order and count the promo redemption in one atomic write.
    final ref = _orders.doc();
    final batch = _db.batch();
    batch.set(ref, order.toCreateMap());
    batch.update(Tenant.col('promos').doc(order.promoCode), {'usedCount': FieldValue.increment(1)});
    await batch.commit();
    return ref.id;
  }

  Stream<AppOrder?> watchOrder(String id) => _orders
      .doc(id)
      .snapshots()
      .map((s) => s.exists ? AppOrder.fromDoc(s) : null);

  /// Orders of one customer, newest first.
  Stream<List<AppOrder>> watchForCustomer(String uid) =>
      _orders.where('userId', isEqualTo: uid).snapshots().map(_sorted);

  /// Recent orders for the restaurant (admin dashboard & queue).
  Stream<List<AppOrder>> watchAll({int limit = 300}) => _orders
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map(AppOrder.fromDoc).toList());

  /// Orders of any restaurant (platform owner overview).
  static Stream<List<AppOrder>> watchOf(String restaurantId, {int limit = 500}) =>
      FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurantId)
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((s) => s.docs.map(AppOrder.fromDoc).toList());

  Stream<List<AppOrder>> watchForRider(String riderId) =>
      _orders.where('riderId', isEqualTo: riderId).snapshots().map(_sorted);

  List<AppOrder> _sorted(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(AppOrder.fromDoc).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Moves an order to [status] and drops a notification in the customer's inbox.
  Future<void> updateStatus(
    AppOrder order,
    OrderStatus status, {
    String? riderId,
    String? riderName,
    String? riderPhone,
  }) async {
    final batch = _db.batch();
    batch.update(_orders.doc(order.id), {
      'status': status.name,
      'riderId': ?riderId,
      'riderName': ?riderName,
      'riderPhone': ?riderPhone,
    });
    if (order.userId.isNotEmpty) {
      batch.set(
        _db.collection('users').doc(order.userId).collection('notifications').doc(),
        {
          'title': _title(status, order),
          'body': status.hint,
          'restaurantId': Tenant.id,
          'orderId': order.id,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        },
      );
    }
    await batch.commit();
  }

  String _title(OrderStatus s, AppOrder o) => switch (s) {
        OrderStatus.placed => 'Order ${o.shortId} placed',
        OrderStatus.preparing => 'Order ${o.shortId} is being prepared',
        OrderStatus.outForDelivery => 'Order ${o.shortId} is on the way',
        OrderStatus.delivered => 'Order ${o.shortId} delivered',
        OrderStatus.cancelled => 'Order ${o.shortId} was cancelled',
      };
}
