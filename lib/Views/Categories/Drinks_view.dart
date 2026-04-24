import 'package:flutter/material.dart';
import 'package:onebite/Models/DrinksModel.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/ViewModels/favouriteItems_viewModel.dart';
import 'package:provider/provider.dart';
import '../../Models/addtoCartModel.dart';
import '../../Models/favourite_item_model.dart';
import '../../Utils/utils.dart';
import '../../ViewModels/CartItem_viewModel.dart';
import '../../ViewModels/admin/addDrink_viewModel.dart';

class DrinksView extends StatefulWidget {
  const DrinksView({super.key});

  @override
  State<DrinksView> createState() => _DrinksViewState();
}

class _DrinksViewState extends State<DrinksView> {
  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<AddDrinkViewModel>(context);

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
          'Drinks',
          style: TextStyle(
            color: Color(0xFFB71C1C),
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
      ),
      body: StreamBuilder<List<DrinksModel>>(
        stream: viewModel.getDrinks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: MyColors.primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading drinks',
                style: TextStyle(color: MyColors.error),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No drinks available',
                style: TextStyle(
                  color: MyColors.text.withOpacity(0.6),
                  fontSize: 16,
                ),
              ),
            );
          }

          List<DrinksModel> drinks = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: drinks.length,
            itemBuilder: (context, index) {
              return _buildDrinkCard(drinks[index], index);
            },
          );
        },
      ),
    );
  }

  Widget _buildDrinkCard(DrinksModel drink, int index) {
    bool isOddIndex = index % 2 == 1;
    Color borderColor = isOddIndex ? Color(0xFFD32F2F) : Colors.transparent;

    return Stack(
      children:[ Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(12),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 100,
                height: 100,
                color: MyColors.lightYellowCategories,
                child: drink.image != null && drink.image!.isNotEmpty
                    ? Image.network(
                  drink.image!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.local_drink,
                      size: 50,
                      color: MyColors.primary,
                    );
                  },
                )
                    : Icon(Icons.local_drink, size: 50, color: MyColors.primary),
              ),
            ),

            SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    drink.name ?? 'Drink',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: MyColors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),

                  Text(
                    drink.category ?? '',
                    style: TextStyle(
                      fontSize: 13,
                      color: MyColors.text.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: 8),

                  Text(
                    '€${drink.price ?? '0.00'}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD32F2F),
                    ),
                  ),
                  SizedBox(height: 2),

                  Text(
                    'from',
                    style: TextStyle(
                      fontSize: 11,
                      color: MyColors.text.withOpacity(0.5),
                    ),
                  ),
                  SizedBox(height: 6),

                  Row(
                    children: [
                      Icon(
                        drink.available == true
                            ? Icons.check_circle
                            : Icons.cancel,
                        size: 13,
                        color: drink.available == true
                            ? Colors.green
                            : MyColors.error,
                      ),
                      SizedBox(width: 4),
                      Text(
                        drink.available == true ? 'Available' : 'Unavailable',
                        style: TextStyle(
                          fontSize: 11,
                          color: drink.available == true
                              ? Colors.green
                              : MyColors.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
        // Favourite icon — top right
        Positioned(
          top: 10,
          right: 10,
          child: GestureDetector(
            onTap: () {

            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Consumer<FavoritesViewModel>(builder: (context,favViewModel,child){
                return FutureBuilder(future: favViewModel.isFavorite(drink.name??''),
    builder: (context,snapshot){
                  bool isfavorite=snapshot.data?? false;
                  return IconButton(onPressed: ()async{
                    FavoriteItemModel favItem = FavoriteItemModel(
                      itemId: drink.name,
                      itemName: drink.name,
                      itemPrice: drink.price,
                      itemImage: drink.image,
                      itemType: 'Drink',
                      description: '',
                      prepTime: '',
                      addedAt: DateTime.now().toIso8601String(),
                    );
                    await favViewModel.toggleFavorite(favItem);
                  }, icon: Icon(isfavorite?Icons.favorite:Icons.favorite_outline, size: 26, color: Colors.red));
    });
    })

            ),
          ),
        ),

        // Cart icon — bottom right
        Positioned(
          bottom: 28,
          right: 10,
          child: GestureDetector(
            onTap: ()async {
              final cartViewModel=Provider.of<CartViewModel>(context,listen: false);

              CartItemModel newItem=CartItemModel(
                itemId: drink.name,
                itemName: drink.name,
                itemImage: drink.image,
                itemPrice: drink.price,
                quantity: 1 ,
                itemType: drink.category,
                extraCheese: false,
                totalPrice: double.tryParse(drink.price ?? '0') ?? 0.0,

              );
              bool success=await cartViewModel.addToCart(newItem, context);
              if(success){
                Utils.flushToastSuccess(context, '');

              }else{
                Utils.flushToastError(context, '');
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Color(0xFFD32F2F),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(Icons.shopping_cart, size: 26, color: Colors.white),
            ),
          ),
        ),

    ]

    );
  }
}