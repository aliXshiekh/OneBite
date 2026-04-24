import 'package:flutter/material.dart';
import 'package:onebite/Models/desertModel.dart';
import 'package:onebite/Models/addtoCartModel.dart';
import 'package:onebite/Utils/utils.dart';
import 'package:onebite/ViewModels/CartItem_viewModel.dart';
import 'package:onebite/ViewModels/detail_screen/desert_detail_viewModel.dart';
import 'package:provider/provider.dart';
import '../../Resources/AppColors.dart';
import '../admin/admin_theme.dart';

class DesertDetailView extends StatefulWidget {
  final DesertModel desert;

  const DesertDetailView({super.key, required this.desert});

  @override
  State<DesertDetailView> createState() => _DesertDetailViewState();
}

class _DesertDetailViewState extends State<DesertDetailView> {

  @override
  void dispose() {
    Provider.of<DesertDetailViewModel>(context, listen: false).reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<DesertDetailViewModel>(context);
    final cartViewModel = Provider.of<CartViewModel>(context, listen: false);

    return Scaffold(
      backgroundColor: MyColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: MyColors.text, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).padding.bottom + 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, -5))],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Price', style: TextStyle(color: MyColors.text.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w600)),
                SizedBox(height: 4),
                Text(
                  '€${viewModel.calculateTotal(widget.desert.price ?? "0").toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: MyColors.titleOrange),
                ),
              ],
            ),
            SizedBox(width: 32),
            Expanded(
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    CartItemModel item = CartItemModel(
                      itemId: widget.desert.name,
                      itemName: widget.desert.name,
                      itemImage: widget.desert.imageUrl,
                      itemPrice: widget.desert.price,
                      quantity: viewModel.quantity,
                      itemType: 'desert',
                      totalPrice: viewModel.calculateTotal(widget.desert.price ?? '0'),
                    );
                    bool success = await cartViewModel.addToCart(item, context);
                    if (success) {
                      Utils.flushToastSuccess(context, 'Added to cart successfully');
                    } else {
                      Utils.flushToastError(context, 'Failed to add item');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [AdminColors.accent1, AdminColors.accent2]),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: AdminColors.accent1.withOpacity(0.4), blurRadius: 12, offset: Offset(0, 6))],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 22),
                          SizedBox(width: 8),
                          Text("Add to Cart", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 340,
              decoration: BoxDecoration(
                color: MyColors.lightYellowCategories,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
              ),
              clipBehavior: Clip.antiAlias,
              child: widget.desert.imageUrl != null && widget.desert.imageUrl!.isNotEmpty
                  ? ColorFiltered(
                      colorFilter: ColorFilter.matrix([
                        1.1, 0, 0, 0, -10,
                        0, 1.1, 0, 0, -10,
                        0, 0, 1.1, 0, -10,
                        0, 0, 0, 1, 0,
                      ]),
                      child: Image.network(
                        widget.desert.imageUrl!,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        color: MyColors.lightYellowCategories,
                        colorBlendMode: BlendMode.multiply,
                      ),
                    )
                  : Center(
                      child: Icon(Icons.cake, size: 120, color: MyColors.primary.withOpacity(0.5)),
                    ),
            ),
            Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.desert.name ?? '',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: MyColors.titleOrange, height: 1.2),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(color: MyColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                        child: Text(
                          '€${widget.desert.price}',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: MyColors.primary),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  if (widget.desert.category != null && widget.desert.category!.isNotEmpty) ...[
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: MyColors.titleOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.desert.category!,
                        style: TextStyle(fontWeight: FontWeight.bold, color: MyColors.titleOrange, fontSize: 12),
                      ),
                    ),
                    SizedBox(height: 16),
                  ],

                  Text(
                    widget.desert.description ?? '',
                    style: TextStyle(fontSize: 15, color: MyColors.text.withOpacity(0.6), height: 1.6),
                  ),
                  SizedBox(height: 24),
                  
                  // Info row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoChip(Icons.people, widget.desert.servingSize ?? '1', 'Serving'),
                      _buildInfoChip(Icons.timer, widget.desert.prepTime ?? '15m', 'Prep Time'),
                      _buildInfoChip(Icons.local_fire_department, widget.desert.calories ?? '-', 'Calories'),
                    ],
                  ),
                  SizedBox(height: 32),
                  
                  // Quantity
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Quantity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: MyColors.text)),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => viewModel.subQuantity(),
                              icon: Icon(Icons.remove, color: MyColors.primary),
                              constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                              padding: EdgeInsets.zero,
                            ),
                            Container(
                              width: 30,
                              alignment: Alignment.center,
                              child: Text('${viewModel.quantity}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: MyColors.text)),
                            ),
                            IconButton(
                              onPressed: () => viewModel.addQuantity(),
                              icon: Icon(Icons.add, color: MyColors.primary),
                              constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                              padding: EdgeInsets.zero,
                            ),
                          ],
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
    );
  }

  Widget _buildInfoChip(IconData icon, String value, String label) {
    return Container(
      width: 100,
      padding: EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Icon(icon, color: MyColors.primary, size: 28),
          SizedBox(height: 8),
          Text(value, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: MyColors.text)),
          SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: MyColors.text.withOpacity(0.5))),
        ],
      ),
    );
  }
}