import 'package:flutter/material.dart';
import 'package:onebite/Models/addtoCartModel.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:provider/provider.dart';

import '../../Models/favourite_item_model.dart';
import '../../Utils/utils.dart';
import '../../ViewModels/CartItem_viewModel.dart';
import '../../ViewModels/favouriteItems_viewModel.dart';

class FavouriteView extends StatefulWidget {
  const FavouriteView({super.key});

  @override
  State<FavouriteView> createState() => _FavouriteViewState();
}

class _FavouriteViewState extends State<FavouriteView> {
  @override
  Widget build(BuildContext context) {
    final favViewModel = Provider.of<FavoritesViewModel>(context);


    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: MyColors.background,
        elevation: 0,
        title: Text(
          'My Favorites',
          style: TextStyle(
            color: MyColors.titleOrange,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          // Clear All Favorites
          IconButton(
            icon: Icon(Icons.delete_outline, color: MyColors.error),
            onPressed: () {
              _showClearAllDialog(context, favViewModel);
            },
          ),
        ],
      ),
      body: StreamBuilder<List<FavoriteItemModel>>(
        stream: favViewModel.getFavorites(),
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: MyColors.primary),
            );
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: MyColors.error),
                  SizedBox(height: 16),
                  Text(
                    'Error loading favorites',
                    style: TextStyle(
                      color: MyColors.error,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            );
          }

          // Empty Favorites
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_outline,
                    size: 100,
                    color: MyColors.text.withOpacity(0.3),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: MyColors.text.withOpacity(0.6),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start adding items to your favorites!',
                    style: TextStyle(
                      fontSize: 14,
                      color: MyColors.text.withOpacity(0.5),
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, RouteName.home);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyColors.titleOrange,
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Browse Menu',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Display Favorites
          List<FavoriteItemModel> favorites = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              return _buildFavoriteCard(favorites[index], favViewModel);
            },
          );
        },
      ),
    );
  }

  // Favorite Item Card
  Widget _buildFavoriteCard(
      FavoriteItemModel item,
      FavoritesViewModel viewModel,
      ) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MyColors.titleOrange.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Item Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 100,
              height: 100,
              color: MyColors.lightYellowCategories,
              child: item.itemImage != null && item.itemImage!.isNotEmpty
                  ? Image.network(
                item.itemImage!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.lunch_dining,
                    size: 50, // ✅ Reduced from 60 to 50
                    color: MyColors.primary,
                  );
                },
              )
                  : Icon(
                Icons.fastfood,
                size: 50,
                color: MyColors.primary,
              ),
            ),
          ),

          SizedBox(width: 12),

          // Item Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                Text(
                  item.itemName ?? 'Item',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: MyColors.text,
                  ),
                ),
                SizedBox(height: 4),

                // Description
                if (item.description != null && item.description!.isNotEmpty)
                  Text(
                    item.description!,
                    style: TextStyle(
                      fontSize: 13,
                      color: MyColors.text.withOpacity(0.6),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                SizedBox(height: 8),

                // Type Badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: MyColors.lightYellowCategories,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.itemType?.toUpperCase() ?? 'FOOD',
                    style: TextStyle(
                      fontSize: 11,
                      color: MyColors.titleOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 8),

                // Price & Prep Time
                Row(
                  children: [
                    // Price
                    Text(
                      '€${item.itemPrice ?? '0.00'}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: MyColors.titleOrange,
                      ),
                    ),
                    SizedBox(width: 12),

                    // Prep Time
                    if (item.prepTime != null && item.prepTime!.isNotEmpty)
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: MyColors.text.withOpacity(0.6),
                          ),
                          SizedBox(width: 4),
                          Text(
                            item.prepTime!,
                            style: TextStyle(
                              fontSize: 12,
                              color: MyColors.text.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Action Buttons Column
          Column(
            children: [
              // Remove from Favorites
              IconButton(
                icon: Icon(Icons.favorite, color: Colors.red, size: 28),
                onPressed: () {
                  _showRemoveDialog(
                    context,
                    viewModel,
                    item.itemId ?? '',
                    item.itemName ?? 'item',
                  );
                },
              ),
              SizedBox(height: 8),

              // Add to Cart (Future feature)
              Container(
                decoration: BoxDecoration(
                  color: MyColors.titleRed,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(Icons.shopping_cart, color: Colors.white, size: 20),
                  onPressed: () async{
                    final cartViewModel=Provider.of<CartViewModel>(context,listen: false);

                    CartItemModel newItem=CartItemModel(
                      itemId: item.itemName,
                      itemName: item.itemName,
                      itemImage: item.itemImage,
                      itemPrice: item.itemPrice,
                      quantity: 1 ,
                      itemType: item.itemType,
                      extraCheese: false,
                      totalPrice: double.tryParse(item.itemPrice ?? '0') ?? 0.0,

                    );
                    bool success=await cartViewModel.addToCart(newItem, context);
                    if(success){
                      Utils.flushToastSuccess(context, '');

                    }else{
                      Utils.flushToastError(context, '');
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Remove Item Dialog
  void _showRemoveDialog(
      BuildContext context,
      FavoritesViewModel viewModel,
      String itemId,
      String itemName,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove from Favorites'),
        content: Text('Remove $itemName from your favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await viewModel.removeFromFavorites(itemId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$itemName removed from favorites'),
                  backgroundColor: MyColors.success,
                ),
              );
            },
            child: Text(
              'Remove',
              style: TextStyle(color: MyColors.error),
            ),
          ),
        ],
      ),
    );
  }

  // Clear All Dialog
  void _showClearAllDialog(
      BuildContext context,
      FavoritesViewModel viewModel,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Favorites'),
        content: Text('Remove all items from your favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await viewModel.clearFavorites();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('All favorites cleared'),
                  backgroundColor: MyColors.success,
                ),
              );
            },
            child: Text(
              'Clear All',
              style: TextStyle(color: MyColors.error),
            ),
          ),
        ],
      ),
    );
  }
}