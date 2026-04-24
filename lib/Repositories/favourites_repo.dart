import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Models/favourite_item_model.dart';

class FavoritesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _collection = 'favorites';

  String? get currentUserId=>_auth.currentUser?.uid;

  //add to favourites
  Future<bool> addToFavorites(FavoriteItemModel item) async {
    try {
      if (currentUserId == null) {
        print(' User not logged in');
        return false;
      }

      // Get current favorites
      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(currentUserId)
          .get();

      List<dynamic> items = [];

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        items = data['items'] ?? [];
      }

      // Check if already in favorites (by itemId)
      bool alreadyExists = items.any((existingItem) =>
      existingItem['itemId'] == item.itemId);

      if (alreadyExists) {
        print('Item already in favorites');
        return false;
      }

      // Add new item
      items.add(item.toJson());

      // Save to Firestore
      await _firestore.collection(_collection).doc(currentUserId).set({
        'userId': currentUserId,
        'items': items,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('Item added to favorites');
      return true;
    } catch (e) {
      print('Error adding to favorites: $e');
      return false;
    }
  }

  //Remove from favourites

  Future<bool> removeFromFavorites(String itemId) async {
    try {
      if (currentUserId == null) return false;

      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(currentUserId)
          .get();

      if (!doc.exists) return false;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      List<dynamic> items = data['items'] ?? [];

      // Remove item by itemId
      items.removeWhere((item) => item['itemId'] == itemId);

      // Save updated list
      await _firestore.collection(_collection).doc(currentUserId).update({
        'items': items,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('Item removed from favorites');
      return true;
    } catch (e) {
      print('Error removing from favorites: $e');
      return false;
    }
  }

  //If the item is favourite
  Future<bool> isFavorite(String itemId) async {
    try {
      if (currentUserId == null) return false;

      DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(currentUserId)
          .get();

      if (!doc.exists) return false;

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      List<dynamic> items = data['items'] ?? [];

      return items.any((item) => item['itemId'] == itemId);
    } catch (e) {
      print('Error checking favorite: $e');
      return false;
    }
  }
  //get favourite items

  Stream<List<FavoriteItemModel>> getFavorites() {
    if (currentUserId == null) {
      return Stream.value([]);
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
          .map((item) => FavoriteItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  //cLEAR ALL FAVOURITES

  Future<bool> clearFavorites() async {
    try {
      if (currentUserId == null) return false;

      await _firestore.collection(_collection).doc(currentUserId).set({
        'userId': currentUserId,
        'items': [],
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('Favorites cleared');
      return true;
    } catch (e) {
      print('Error clearing favorites: $e');
      return false;
    }
  }

}