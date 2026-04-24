import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Models/burgerModel.dart';
import 'package:provider/provider.dart';
import '../../Models/favourite_item_model.dart';
import '../../Utils/routes/AppRoutes.dart';
import '../../ViewModels/admin/addBurger_viewModel.dart';
import '../../ViewModels/favouriteItems_viewModel.dart';


class BurgerView extends StatefulWidget {
  const BurgerView({super.key});

  @override
  State<BurgerView> createState() => _BurgerViewState();
}

class _BurgerViewState extends State<BurgerView> {
  final AddburgerViewmodel _viewModel = AddburgerViewmodel();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF9E6), // Light yellow background
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF9E6),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: MyColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Burgers',
          style: TextStyle(
            color: Color(0xFFB71C1C), // Dark red
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
      ),
      body: StreamBuilder<List<BurgerModel>>(
        stream: _viewModel.fetchBurgers(),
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
              child: Text(
                'Error loading burgers',
                style: TextStyle(color: MyColors.error),
              ),
            );
          }

          // No burgers
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No burgers available',
                style: TextStyle(
                  color: MyColors.text.withOpacity(0.6),
                  fontSize: 16,
                ),
              ),
            );
          }

          // Display burgers
          List<BurgerModel> burgers = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: burgers.length,
            itemBuilder: (context, index) {
              return InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      RouteName.burgerDetail,
                      arguments: burgers[index],
                    );
                  },
                  child: _buildBurgerCard(burgers[index]));
            },
          );
        },
      ),
    );
  }

  Widget _buildBurgerCard(BurgerModel burger) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(12), // ✅ Reduced from 16 to 12
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(0xFFD32F2F), // Red border for all cards
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Burger Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 100, // ✅ Reduced from 120 to 100
              height: 100, // ✅ Reduced from 120 to 100
              color: MyColors.lightYellowCategories,
              child: burger.imageUrl != null && burger.imageUrl!.isNotEmpty
                  ? Image.network(
                burger.imageUrl!,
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
                Icons.lunch_dining,
                size: 50, // ✅ Reduced from 60 to 50
                color: MyColors.primary,
              ),
            ),
          ),

          SizedBox(width: 12), // ✅ Reduced from 16 to 12

          // Burger Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Burger Name
                Text(
                  burger.name ?? 'Burger',
                  style: TextStyle(
                    fontSize: 18, // ✅ Reduced from 20 to 18
                    fontWeight: FontWeight.bold,
                    color: MyColors.text,
                  ),
                  maxLines: 1, // ✅ Added max lines
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),

                // Description
                Text(
                  burger.description ?? '',
                  style: TextStyle(
                    fontSize: 13, // ✅ Reduced from 14 to 13
                    color: MyColors.text.withOpacity(0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8),

                // Price
                Text(
                  '€${burger.price ?? '0.00'}',
                  style: TextStyle(
                    fontSize: 18, // ✅ Reduced from 20 to 18
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD32F2F), // Red price
                  ),
                ),
                SizedBox(height: 2),

                // "from" text
                Text(
                  'from',
                  style: TextStyle(
                    fontSize: 11, // ✅ Reduced from 12 to 11
                    color: MyColors.text.withOpacity(0.5),
                  ),
                ),
                SizedBox(height: 6),

                // Servings, Time, Rating
                Row(
                  children: [
                    // Servings
                    Icon(
                      Icons.people,
                      size: 13, // ✅ Reduced from 14 to 13
                      color: MyColors.text.withOpacity(0.6),
                    ),
                    SizedBox(width: 3),
                    Text(
                      '1-1',
                      style: TextStyle(
                        fontSize: 11, // ✅ Reduced from 12 to 11
                        color: MyColors.text.withOpacity(0.6),
                      ),
                    ),
                    SizedBox(width: 8),

                    // Time
                    Icon(
                      Icons.access_time,
                      size: 13, // ✅ Reduced from 14 to 13
                      color: MyColors.text.withOpacity(0.6),
                    ),
                    SizedBox(width: 3),
                    Text(
                      burger.prepTime ?? '20m',
                      style: TextStyle(
                        fontSize: 11, // ✅ Reduced from 12 to 11
                        color: MyColors.text.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),

                // Rating Stars
                Row(
                  children: [
                    _buildStarRating(8.9),
                    SizedBox(width: 6),
                    Text(
                      '8.9',
                      style: TextStyle(
                        fontSize: 11, // ✅ Reduced from 12 to 11
                        color: MyColors.text.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 8), // ✅ Added spacing before button

          // Favorite Button
          Container(
            width: 44, // ✅ Reduced from 50 to 44
            height: 44, // ✅ Reduced from 50 to 44
            decoration: BoxDecoration(
              color: MyColors.background,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Consumer<FavoritesViewModel>(
              builder: (context, favViewModel, child) {
                return FutureBuilder(
                  future: favViewModel.isFavorite(burger.name ?? ''),
                  builder: (context, snapshot) {
                    bool isFavourite = snapshot.data ?? false;

                    return IconButton(
                      padding: EdgeInsets.zero, // ✅ Remove default padding
                      icon: Icon(
                        isFavourite ? Icons.favorite : Icons.favorite_outline,
                        color: Colors.red,
                        size: 22, // ✅ Reduced from 24 to 22
                      ),
                      onPressed: () async {
                        FavoriteItemModel favItem = FavoriteItemModel(
                          itemId: burger.name,
                          itemName: burger.name,
                          itemPrice: burger.price,
                          itemImage: burger.imageUrl,
                          itemType: 'burger',
                          description: burger.description,
                          prepTime: burger.prepTime,
                          addedAt: DateTime.now().toIso8601String(),
                        );
                        bool success = await favViewModel.toggleFavorite(favItem);

                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isFavourite
                                    ? '${burger.name} removed from favorites'
                                    : '${burger.name} added to favorites',
                              ),
                              backgroundColor: isFavourite
                                  ? MyColors.error
                                  : MyColors.success,
                              duration: Duration(seconds: 1),
                            ),
                          );
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Star Rating Widget
  Widget _buildStarRating(double rating) {
    // Convert rating to 5-star scale (8.9/10 = 4.45/5)
    double starRating = (rating / 10) * 5;

    return Row(
      children: List.generate(5, (index) {
        if (index < starRating.floor()) {
          // Full star
          return Icon(Icons.star, size: 16, color: Colors.orange);
        } else if (index < starRating) {
          // Half star
          return Icon(Icons.star_half, size: 16, color: Colors.orange);
        } else {
          // Empty star
          return Icon(Icons.star_border, size: 16, color: Colors.orange);
        }
      }),
    );
  }
}