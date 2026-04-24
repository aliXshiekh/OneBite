import 'package:flutter/material.dart';
import 'package:onebite/Models/desertModel.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/utils.dart';
import 'package:onebite/ViewModels/admin/addDesert_viewModel.dart';
import 'package:provider/provider.dart';
import '../../Models/favourite_item_model.dart';
import '../../Utils/routes/AppRoutes.dart';
import '../../ViewModels/favouriteItems_viewModel.dart';

class DessertsView extends StatefulWidget {
  const DessertsView({super.key});

  @override
  State<DessertsView> createState() => _DessertsViewState();
}

class _DessertsViewState extends State<DessertsView> {
  final AddDesertViewModel _viewModel = AddDesertViewModel();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFF9E6),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF9E6),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: MyColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Desserts',
          style: TextStyle(
            color: Color(0xFFB71C1C),
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
      ),
      body: StreamBuilder<List<DesertModel>>(
        stream: _viewModel.getDesert(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: MyColors.primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading desserts',
                style: TextStyle(color: MyColors.error),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No desserts available',
                style: TextStyle(
                  color: MyColors.text.withOpacity(0.6),
                  fontSize: 16,
                ),
              ),
            );
          }

          List<DesertModel> desserts = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: desserts.length,
            itemBuilder: (context, index) {
              return InkWell(
                  onTap: (){
                    Navigator.pushNamed(context, RouteName.desertDetail,arguments: desserts[index]);
                  },
                  child: _buildDesertCard(desserts[index]));
            },
          );
        },
      ),
    );
  }

  Widget _buildDesertCard(DesertModel desert) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFFD32F2F), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center, // ✅ centers image vertically
        children: [
          // Image — centered
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 90,
              height: 90,
              color: MyColors.lightYellowCategories,
              child: desert.imageUrl != null && desert.imageUrl!.isNotEmpty
                  ? Image.network(
                desert.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.icecream, size: 40, color: MyColors.primary),
              )
                  : Icon(Icons.icecream, size: 40, color: MyColors.primary),
            ),
          ),

          SizedBox(width: 10),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  desert.name ?? 'Dessert',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: MyColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 3),

                Text(
                  desert.description ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    color: MyColors.text.withOpacity(0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 6),

                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: MyColors.lightYellowCategories,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    desert.category ?? '',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: MyColors.text.withOpacity(0.8),
                    ),
                  ),
                ),

                SizedBox(height: 6),

                Row(
                  children: [
                    Text(
                      '€${desert.price ?? '0.00'}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD32F2F),
                      ),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'from',
                      style: TextStyle(
                        fontSize: 11,
                        color: MyColors.text.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 6),

                // Info row
                Row(
                  children: [
                    Icon(Icons.people,
                        size: 12, color: MyColors.text.withOpacity(0.6)),
                    SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        desert.servingSize ?? '1',
                        style: TextStyle(
                            fontSize: 11,
                            color: MyColors.text.withOpacity(0.6)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.access_time,
                        size: 12, color: MyColors.text.withOpacity(0.6)),
                    SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        desert.prepTime ?? '15m',
                        style: TextStyle(
                            fontSize: 11,
                            color: MyColors.text.withOpacity(0.6)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.local_fire_department,
                        size: 12, color: MyColors.text.withOpacity(0.6)),
                    SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        desert.calories ?? '',
                        style: TextStyle(
                            fontSize: 11,
                            color: MyColors.text.withOpacity(0.6)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 5),

                Row(
                  children: [
                    _buildStarRating(4.5),
                    SizedBox(width: 4),
                    Text(
                      '4.5',
                      style: TextStyle(
                          fontSize: 11,
                          color: MyColors.text.withOpacity(0.6)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 8),

          // Favourite button — back at right, centered vertically
          Consumer<FavoritesViewModel>(
            builder: (context, favViewModel, child) {
              return FutureBuilder(
                future: favViewModel.isFavorite(desert.name ?? ''),
                builder: (context, snapshot) {
                  bool isFavourite = snapshot.data ?? false;
                  return Container(
                    width: 36,
                    height: 36,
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
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        isFavourite ? Icons.favorite : Icons.favorite_outline,
                        color: Colors.red,
                        size: 18,
                      ),
                      onPressed: () async {
                        FavoriteItemModel favItem = FavoriteItemModel(
                          itemId: desert.name,
                          itemName: desert.name,
                          itemPrice: desert.price,
                          itemImage: desert.imageUrl,
                          itemType: 'desert',
                          description: desert.description,
                          prepTime: desert.prepTime,
                          addedAt: DateTime.now().toIso8601String(),
                        );
                        bool success =
                        await favViewModel.toggleFavorite(favItem);
                        if (success) {
                          Utils.flushToastSuccess(context, '');
                        } else {
                          Utils.flushToastError(context, '');
                        }
                      },
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStarRating(double rating) {
    return Row(
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, size: 16, color: Colors.orange);
        } else if (index < rating) {
          return Icon(Icons.star_half, size: 16, color: Colors.orange);
        } else {
          return Icon(Icons.star_border, size: 16, color: Colors.orange);
        }
      }),
    );
  }
}