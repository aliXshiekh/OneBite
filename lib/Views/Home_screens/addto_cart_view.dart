import 'package:flutter/material.dart';
import 'package:onebite/Models/addtoCartModel.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/ViewModels/CartItem_viewModel.dart';
import 'package:provider/provider.dart';

class CartView extends StatefulWidget {
  const CartView({super.key});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  @override
  Widget build(BuildContext context) {
    final cartViewModel = Provider.of<CartViewModel>(context);

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: MyColors.background,
        elevation: 0,
        title: Text(
          'My Cart',
          style: TextStyle(
            color: MyColors.titleOrange,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          // Clear Cart Button
          IconButton(
            icon: Icon(Icons.delete_outline, color: MyColors.error),
            onPressed: () {
              _showClearCartDialog(context, cartViewModel);
            },
          ),
        ],
      ),
      body: StreamBuilder<List<CartItemModel>>(
        stream: cartViewModel.getCartItems(),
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
                    'Error loading cart',
                    style: TextStyle(
                      color: MyColors.error,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            );
          }

          // Empty Cart
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 100,
                    color: MyColors.text.withOpacity(0.3),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: MyColors.text.withOpacity(0.6),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add items to get started!',
                    style: TextStyle(
                      fontSize: 14,
                      color: MyColors.text.withOpacity(0.5),
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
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

          // Display Cart Items
          List<CartItemModel> cartItems = snapshot.data!;
          return Column(
            children: [
              // Cart Items List
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    return _buildCartItemCard(
                      cartItems[index],
                      index,
                      cartViewModel,
                    );
                  },
                ),
              ),

              // Bottom Summary
              _buildBottomSummary(cartItems, cartViewModel),
            ],
          );
        },
      ),
    );
  }

  // Cart Item Card
  Widget _buildCartItemCard(
      CartItemModel item,
      int index,
      CartViewModel viewModel,
      ) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(10), // ✅ Reduced from 12 to 10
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
              width: 70, // ✅ Reduced from 80 to 70
              height: 70, // ✅ Reduced from 80 to 70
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
                size: 35, // ✅ Reduced from 40 to 35
                color: MyColors.primary,
              ),
            ),
          ),

          SizedBox(width: 10), // ✅ Reduced from 12 to 10

          // Item Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                Text(
                  item.itemName ?? 'Item',
                  style: TextStyle(
                    fontSize: 15, // ✅ Reduced from 16 to 15
                    fontWeight: FontWeight.bold,
                    color: MyColors.text,
                  ),
                  maxLines: 1, // ✅ Added
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 3),

                // Type
                Text(
                  item.itemType?.toUpperCase() ?? '',
                  style: TextStyle(
                    fontSize: 10, // ✅ Reduced from 12 to 10
                    color: MyColors.text.withOpacity(0.5),
                  ),
                ),
                SizedBox(height: 3),

                // Extra Cheese
                if (item.extraCheese == true)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: MyColors.lightYellowCategories,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '+ Extra Cheese',
                      style: TextStyle(
                        fontSize: 9, // ✅ Reduced from 10 to 9
                        color: MyColors.titleOrange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SizedBox(height: 6),

                // Price & Quantity Controls
                Row(
                  children: [
                    // Price
                    Text(
                      '€${item.totalPrice?.toStringAsFixed(2) ?? '0.00'}',
                      style: TextStyle(
                        fontSize: 16, // ✅ Reduced from 18 to 16
                        fontWeight: FontWeight.bold,
                        color: MyColors.titleOrange,
                      ),
                    ),
                    Spacer(),

                    // Quantity Controls
                    Row(
                      children: [
                        // Minus
                        InkWell(
                          onTap: () {
                            if ((item.quantity ?? 1) > 1) {
                              viewModel.updateQuantity(
                                index,
                                (item.quantity ?? 1) - 1,
                              );
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(3), // ✅ Reduced from 4 to 3
                            decoration: BoxDecoration(
                              color: MyColors.lightYellowCategories,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Icon(
                              Icons.remove,
                              size: 16, // ✅ Reduced from 18 to 16
                              color: MyColors.titleOrange,
                            ),
                          ),
                        ),
                        SizedBox(width: 8), // ✅ Reduced from 12 to 8

                        // Quantity
                        Text(
                          '${item.quantity ?? 1}',
                          style: TextStyle(
                            fontSize: 14, // ✅ Reduced from 16 to 14
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8), // ✅ Reduced from 12 to 8

                        // Plus
                        InkWell(
                          onTap: () {
                            viewModel.updateQuantity(
                              index,
                              (item.quantity ?? 1) + 1,
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(3), // ✅ Reduced from 4 to 3
                            decoration: BoxDecoration(
                              color: MyColors.titleOrange,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Icon(
                              Icons.add,
                              size: 16, // ✅ Reduced from 18 to 16
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 4), // ✅ Reduced from 8 to 4

          // Delete Button
          Container(
            width: 36, // ✅ Added fixed width
            height: 36, // ✅ Added fixed height
            decoration: BoxDecoration(
              color: MyColors.error.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero, // ✅ Remove default padding
              icon: Icon(
                Icons.delete_outline,
                color: MyColors.error,
                size: 20, // ✅ Reduced icon size
              ),
              onPressed: () {
                _showDeleteDialog(
                  context,
                  viewModel,
                  index,
                  item.itemName ?? 'item',
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Summary
  Widget _buildBottomSummary(
      List<CartItemModel> items,
      CartViewModel viewModel,
      ) {
    // Calculate totals
    double subtotal = 0.0;
    for (var item in items) {
      subtotal += (item.totalPrice ?? 0.0);
    }
    double tax = subtotal * 0.1; // 10% tax
    double total = subtotal + tax;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Subtotal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal',
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  '€${subtotal.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),

            // Tax
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tax (10%)',
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  '€${tax.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),

            Divider(),

            SizedBox(height: 12),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '€${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: MyColors.titleOrange,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Checkout Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, RouteName.checkout,
                  arguments: {
                    'total':total,
                    'cartItems':items
                  }
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyColors.titleRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: InkWell(
                  onTap: (){
                    Navigator.pushNamed(context, RouteName.checkout,
                    arguments: {
                      'total':total,
                      'cartItems':items
                    },
                    );

                  },
                  child: Text(
                    'Proceed to Checkout',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Delete Dialog
  void _showDeleteDialog(
      BuildContext context,
      CartViewModel viewModel,
      int index,
      String itemName,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Item'),
        content: Text('Remove $itemName from cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await viewModel.removeItem(index);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$itemName removed from cart'),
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

  // Clear Cart Dialog
  void _showClearCartDialog(
      BuildContext context,
      CartViewModel viewModel,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Cart'),
        content: Text('Remove all items from cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await viewModel.clearCart();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Cart cleared'),
                  backgroundColor: MyColors.success,
                ),
              );
            },
            child: Text(
              'Clear',
              style: TextStyle(color: MyColors.error),
            ),
          ),
        ],
      ),
    );
  }
}