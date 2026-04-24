import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:onebite/Models/OrderModel.dart';
import 'package:onebite/Models/addtoCartModel.dart';
import 'package:onebite/Repositories/Order_Repo.dart';
import 'package:onebite/Repositories/auth_repository/login_repo.dart';
import 'package:permission_handler/permission_handler.dart';
import '../Models/userModel.dart';

class OrderViewModel extends ChangeNotifier {
  final repo = OrderRepo();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  bool _isloading = false;
  bool get isloading => _isloading;

  Future<bool> placeOrder({
    required List<CartItemModel> cartItems,
    required double subTotal,
    required double deliveryFee,
    required double grandTotal,
    required String deliveryName,
    required String deliveryPhone,
    required String deliveryAddress,
    String? paymentMethod,
    String? orderNotes,
  }) async {
    try {
      _isloading = true;
      notifyListeners();

      final AuthUser = _auth.currentUser;
      if (AuthUser == null) return false;

      final userDoc = await _firestore.collection('users').doc(AuthUser.uid).get();
      final userData = userDoc.data();

      final itemList = cartItems.map((item) => {
        'itemName': item.itemName,
        'itemPrice': item.itemPrice,
        'itemImage': item.itemImage,
        'itemType': item.itemType,
        'quantity': item.quantity,
        'totalPrice': item.totalPrice,
        'extraCheese': item.extraCheese,
      }).toList();

      OrderModel newOrder = OrderModel(
        userId: AuthUser.uid,
        userName: userData?['name'] ?? AuthUser.displayName ?? 'User',
        userEmail: userData?['email'] ?? AuthUser.email,
        userAddress: userData?['address'] ?? '',
        userPhone: userData?['phone'] ?? '',
        deliveryInfo: {
          'name': deliveryName,
          'phone': deliveryPhone,
          'address': deliveryAddress,
        },
        items: itemList,
        subtotal: subTotal,
        deliveryFee: deliveryFee,
        grandTotal: grandTotal,
        status: 'OrderPlaced',
        isDelivered: false,
        createdAt: DateTime.now().toIso8601String(),
        paymentMethod: paymentMethod,
        orderNotes: orderNotes,
      );

      return await repo.placeOrder(newOrder);
    } catch (e) {
      print("viewModel error $e");
      return false;
    } finally {
      _isloading = false;
      notifyListeners();
    }
  }

  Stream<List<OrderModel>> getUserActiveOrders() => repo.getUserActiveOrders();
  Stream<List<OrderModel>> getUserCompletedOrders() => repo.getUserCompletedOrders();
  Stream<List<OrderModel>> getRiderCompletedOrders() {
    final riderId = _auth.currentUser?.uid;
    if (riderId == null) return const Stream.empty();
    return repo.getRiderCompletedOrders(riderId);
  }

  Stream<List<OrderModel>> getTodaysOrders() => repo.getTodaysOrders();
  Stream<List<OrderModel>> getNewOrders() => repo.getNewOrders();
  Stream<List<OrderModel>> getPreparingOrders() => repo.getPreparingOrders();

  Future<List<UserModel>> getRiders() {
    return LoginRepository().getRiders();
  }

  Stream<List<OrderModel>> getCompletedOrders() => repo.getCompletedOrders();

  Future<bool> advanceOrderStatus(
    String orderId, 
    String currentStatus, {
    String? deliveryPersonName,
    String? deliveryPersonPhone,
    String? deliveryPersonId,
  }) {
    String nextStatus;
    if (currentStatus == 'OrderPlaced' || currentStatus == 'pending') {
      nextStatus = 'BeingPrepared';
    } else if (currentStatus == 'BeingPrepared' || currentStatus == 'preparing') {
      nextStatus = 'OutForDelivery';
    } else {
      nextStatus = 'OrderDelivered';
    }
    return repo.updateOrderStatus(
      orderId, 
      nextStatus,
      deliveryPersonName: deliveryPersonName,
      deliveryPersonPhone: deliveryPersonPhone,
      deliveryPersonId: deliveryPersonId,
    );
  }

  Stream<List<OrderModel>> getRiderActiveOrders() {
    final riderId = _auth.currentUser?.uid;
    if (riderId == null) return const Stream.empty();
    return repo.getRiderActiveOrders(riderId);
  }

  Future<bool> completeOrder(String orderId) {
    stopLocationTracking(); // Fail-safe to ensure tracking stops
    return repo.updateOrderStatus(orderId, 'OrderDelivered');
  }

  StreamSubscription<Position>? _locationSubscription;

  // for rider to start uploading location to Firestore
  Future<void> startLocationTracking(String orderId) async {
    // Cancel any existing subscription first to prevent duplicates
    await _locationSubscription?.cancel();

    // Ask permission first
    final status = await Permission.location.request();
    if (!status.isGranted) return;

    // Start listening to GPS every 5 seconds
    _locationSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // update every 10 meters moved
      ),
    ).listen((Position position) async {
      // Save rider's location to Firestore inside the order
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({
        'riderLat': position.latitude,
        'riderLng': position.longitude,
        'locationUpdatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  //for rider to stop uploading the location
  void stopLocationTracking() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
  }

  //for customer to get live location of the rider
  Stream<Map<String, double>?> getRiderLocation(String orderId) {
    return FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      final data = doc.data();
      if (data?['riderLat'] == null || data?['riderLng'] == null) return null;
      return {
        'lat': (data!['riderLat'] as num).toDouble(),
        'lng': (data['riderLng'] as num).toDouble(),
      };
    });
  }
}