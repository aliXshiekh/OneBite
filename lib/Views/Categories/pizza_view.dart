import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Models/PizzaModel.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/Utils/utils.dart';
import 'package:onebite/ViewModels/admin/addPizza_viewModel.dart';
import 'package:onebite/ViewModels/favouriteItems_viewModel.dart';
import 'package:provider/provider.dart';

import '../../Models/favourite_item_model.dart';

class PizzaView extends StatefulWidget {
  const PizzaView({super.key});

  @override
  State<PizzaView> createState() => _PizzaViewState();
}

class _PizzaViewState extends State<PizzaView> {
  @override
  Widget build(BuildContext context) {
    final _viewModel = Provider.of<AddpizzaViewmodel>(context);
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
          'Pizza',
          style: TextStyle(
            color: Color(0xFFB71C1C), // Dark red
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
      ),
      body: StreamBuilder<List<PizzaModel>>(
        stream: _viewModel.fetchPizzas(),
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
                'Error loading pizzas',
                style: TextStyle(color: MyColors.error),
              ),
            );
          }

          // No pizzas
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No pizzas available',
                style: TextStyle(
                  color: MyColors.text.withOpacity(0.6),
                  fontSize: 16,
                ),
              ),
            );
          }

          // Display pizzas
          List<PizzaModel> pizzas = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: pizzas.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RouteName.pizzaDetail,
                    arguments: pizzas[index],
                  );
                },
                child: _buildPizzaCard(pizzas[index], index),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPizzaCard(PizzaModel pizza, int index) {
    // Alternate border colors
    bool isOddIndex = index % 2 == 1;
    Color borderColor = isOddIndex ? Color(0xFFD32F2F) : Colors.transparent;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(12), // ✅ Reduced from 16 to 12
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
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
          // Pizza Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 100, // ✅ Reduced from 120 to 100
              height: 100, // ✅ Reduced from 120 to 100
              color: MyColors.lightYellowCategories,
              child: pizza.imageUrl != null && pizza.imageUrl!.isNotEmpty
                  ? Image.network(
                pizza.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.local_pizza,
                    size: 50, // ✅ Reduced from 60 to 50
                    color: MyColors.primary,
                  );
                },
              )
                  : Icon(Icons.local_pizza, size: 50, color: MyColors.primary),
            ),
          ),

          SizedBox(width: 12), // ✅ Reduced from 16 to 12

          // Pizza Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pizza Name
                Text(
                  pizza.name ?? 'Pizza',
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
                  pizza.description ?? '',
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
                  '€${pizza.price ?? '0.00'}',
                  style: TextStyle(
                    fontSize: 18, // ✅ Reduced from 20 to 18
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD32F2F),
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
                      '2-3',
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
                      pizza.prepTime ?? '30m',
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
                    _buildStarRating(4.7),
                    SizedBox(width: 6),
                    Text(
                      '4.7',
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
                  future: favViewModel.isFavorite(pizza.name ?? ''),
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
                          itemId: pizza.name,
                          itemName: pizza.name,
                          itemPrice: pizza.price,
                          itemImage: pizza.imageUrl,
                          itemType: 'pizza',
                          description: pizza.description,
                          prepTime: pizza.prepTime,
                          addedAt: DateTime.now().toIso8601String(),
                        );
                        bool success = await favViewModel.toggleFavorite(favItem);

                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isFavourite
                                    ? '${pizza.name} removed from favorites'
                                    : '${pizza.name} added to favorites',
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
    return Row(
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          // Full star
          return Icon(Icons.star, size: 16, color: Colors.orange);
        } else if (index < rating) {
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
