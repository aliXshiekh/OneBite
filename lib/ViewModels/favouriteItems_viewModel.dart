import 'package:flutter/foundation.dart';
import '../Models/favourite_item_model.dart';
import '../Repositories/favourites_repo.dart';

class FavoritesViewModel extends ChangeNotifier {
  final FavoritesRepository _repo = FavoritesRepository();

  // Track favorite status for each item
  Map<String, bool> _favoriteStatus = {};

  // Add to favorites
  Future<bool> addToFavorites(FavoriteItemModel item) async {
    bool success = await _repo.addToFavorites(item);
    if (success) {
      _favoriteStatus[item.itemId ?? ''] = true;
      notifyListeners();
    }
    return success;
  }

  // Remove from favorites
  Future<bool> removeFromFavorites(String itemId) async {
    bool success = await _repo.removeFromFavorites(itemId);
    if (success) {
      _favoriteStatus[itemId] = false;
      notifyListeners();
    }
    return success;
  }

  // Toggle favorite
  Future<bool> toggleFavorite(FavoriteItemModel item) async {
    String itemId = item.itemId ?? '';
    bool isFav = await isFavorite(itemId);

    if (isFav) {
      return await removeFromFavorites(itemId);
    } else {
      return await addToFavorites(item);
    }
  }

  // Check if item is favorite
  Future<bool> isFavorite(String itemId) async {
    // Check cache first
    if (_favoriteStatus.containsKey(itemId)) {
      return _favoriteStatus[itemId]!;
    }

    // Check Firestore
    bool isFav = await _repo.isFavorite(itemId);
    _favoriteStatus[itemId] = isFav;
    return isFav;
  }

  // Get all favorites (Stream)
  Stream<List<FavoriteItemModel>> getFavorites() {
    return _repo.getFavorites();
  }

  // Clear all favorites
  Future<bool> clearFavorites() async {
    bool success = await _repo.clearFavorites();
    if (success) {
      _favoriteStatus.clear();
      notifyListeners();
    }
    return success;
  }
}