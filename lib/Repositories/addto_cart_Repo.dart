import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:onebite/Utils/utils.dart';
import '../Models/addtoCartModel.dart';

class CartRepo{
  final FirebaseFirestore _firestore=FirebaseFirestore.instance;
  final String _collection= 'carts';
  final FirebaseAuth _auth=FirebaseAuth.instance;

  String? get currentUserId=>_auth.currentUser?.uid;

  // add to_cart item

  Future<bool> addtocart(CartItemModel item,BuildContext context)async {
    try{
      if(currentUserId==null){
        Utils.flushToastError(context, 'User is not logged in');
      }

      DocumentSnapshot doc=await _firestore.collection(_collection).doc(currentUserId).get();

      List<dynamic> items=[];

      if(doc.exists){
        Map<String,dynamic>data= doc.data() as Map<String,dynamic>;
        items=data['items'];
      }
      items.add(item.toJson());

      await _firestore.collection(_collection).doc(currentUserId).set({
        'userId':currentUserId,
        'items':items,
        'updatedAt':DateTime.now().toIso8601String(),

      });
      Utils.flushToastSuccess(context, 'Item added to cart');
      return true;


    }catch(e){
      Utils.flushToastError(context, 'here occurs an error in adding item to cart: $e');
      return false;
    }
  }
// get items in cart
  Stream<List<CartItemModel>> getCartItems(){
    if (currentUserId == null) {
      return Stream.value([]); // Return empty if not logged in
    }

    return _firestore
        .collection(_collection)
        .doc(currentUserId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) {
        return [];
      }

      Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
      List<dynamic> itemsData = data['items'] ?? [];

      return itemsData
          .map((item) => CartItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }


  //update item quantity

  Future<bool> updateItemQuantity(int itemIndex,int newQuantity)async{
    try {
      if (currentUserId == null) return false;

      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(currentUserId)
          .get();

      if (!doc.exists) return false;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      List<dynamic> items = data['items'] ?? [];

      if (itemIndex < 0 || itemIndex >= items.length) return false;

      // Update quantity
      items[itemIndex]['quantity'] = newQuantity;

      // Recalculate total price
      double basePrice = double.tryParse(items[itemIndex]['itemPrice'] ?? '0') ?? 0;
      bool extraCheese = items[itemIndex]['extraCheese'] ?? false;
      double cheesePrice = extraCheese ? 1.0 : 0.0;
      items[itemIndex]['totalPrice'] = (basePrice + cheesePrice) * newQuantity;

      // Save
      await _firestore.collection(_collection).doc(currentUserId).update({
        'items': items,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('✅ Quantity updated');
      return true;
    } catch (e) {
      print('❌ Error updating quantity: $e');
      return false;
    }


  }
  //remove item from cart

  Future<bool> removeItem(int index)async{
    try {
      if (currentUserId == null) return false;

      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(currentUserId)
          .get();

      if (!doc.exists) return false;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      List<dynamic> items = data['items'] ?? [];

      if (index < 0 || index >= items.length) return false;

      // Remove item
      items.removeAt(index);

      // Save
      await _firestore.collection(_collection).doc(currentUserId).update({
        'items': items,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('✅ Item removed');
      return true;
    } catch (e) {
      print('❌ Error removing item: $e');
      return false;
    }

  }
// clear cart
  Future<bool> clearCart() async {
    try {
      if (currentUserId == null) return false;

      await _firestore.collection(_collection).doc(currentUserId).set({
        'userId': currentUserId,
        'items': [],
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('✅ Cart cleared');
      return true;
    } catch (e) {
      print('❌ Error clearing cart: $e');
      return false;
    }
  }

  // Cart total

Future<double> getCartTotal()async{
  try {
    if (currentUserId == null) return 0.0;

    DocumentSnapshot doc = await _firestore
        .collection(_collection)
        .doc(currentUserId)
        .get();

    if (!doc.exists) return 0.0;

    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    List<dynamic> items = data['items'] ?? [];

    double total = 0.0;
    for (var item in items) {
      total += (item['totalPrice'] ?? 0.0).toDouble();
    }

    return total;
  } catch (e) {
    print('❌ Error calculating total: $e');
    return 0.0;
  }
}


}