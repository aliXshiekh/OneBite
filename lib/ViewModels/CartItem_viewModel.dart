import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:onebite/Repositories/addto_cart_Repo.dart';
import '../Models/addtoCartModel.dart';

class CartViewModel extends ChangeNotifier {
  final CartRepo _repo = CartRepo();

  // Add item to cart
  Future<bool> addToCart(CartItemModel item,BuildContext context) async {
    bool success = await _repo.addtocart(item,context);
    notifyListeners();
    return success;
  }

  // Get cart items (Stream)
  Stream<List<CartItemModel>> getCartItems() {
    return _repo.getCartItems();
  }

  // Update quantity
  Future<bool> updateQuantity(int index, int newQuantity) async {
    bool success = await _repo.updateItemQuantity(index, newQuantity);
    notifyListeners();
    return success;
  }

  // Remove item
  Future<bool> removeItem(int index) async {
    bool success = await _repo.removeItem(index);
    notifyListeners();
    return success;
  }

  // Clear cart
  Future<bool> clearCart() async {
    bool success = await _repo.clearCart();
    notifyListeners();
    return success;
  }

  // Get total
  Future<double> getCartTotal() async {
    return await _repo.getCartTotal();
  }
}