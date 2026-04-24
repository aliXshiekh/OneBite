import 'package:flutter/material.dart';
import 'package:onebite/Models/dealsModel.dart';
import 'package:onebite/ViewModels/CartItem_viewModel.dart';
import 'package:onebite/ViewModels/admin/addDeal_viewModel.dart';
import 'package:provider/provider.dart';

import '../../Models/addtoCartModel.dart';
import '../../Resources/AppColors.dart';
import '../../Utils/utils.dart';

class DealDetailView  extends StatelessWidget {
  final DealsModel deal;
  const DealDetailView ({super.key,required this.deal});

  // to convert deal discount string to numeric value
  double parseString(String discount) {
    final cleaned = discount.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final cartViewModel=Provider.of<CartViewModel>(context);
    final dealViewModel=Provider.of<AddDealsViewModel>(context);
    //final deal = ModalRoute.of(context)!.settings.arguments as DealsModel;

    return Scaffold(
      backgroundColor: MyColors.background,
      body: CustomScrollView(
        slivers: [
          // ========== SLIVER APP BAR ==========
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: Color(0xFFFF6B6B),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_back, color: MyColors.titleRed, size: 20),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // ✅ Deal image as background
                  deal.imageUrl != null && deal.imageUrl!.isNotEmpty
                      ? Image.network(
                    deal.imageUrl!,
                    fit: BoxFit.cover,
                    color: MyColors.lightYellowCategories,
                    colorBlendMode: BlendMode.darken,
                    errorBuilder: (context, error, stackTrace) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                        ),
                      ),
                    ),
                  )
                      : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                      ),
                    ),
                  ),

                  // ✅ Gradient overlay so text stays readable over the image
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.15),
                          Colors.black.withOpacity(0.65),
                        ],
                      ),
                    ),
                  ),

                  // Decorative circles (keep as before)
                  Positioned(
                    top: -40,
                    right: -40,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 80,
                    right: 40,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),

                  // Content — title, badge, subtitle (unchanged)
                  Positioned(
                    bottom: 30,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.local_fire_department,
                                  color: Color(0xFFFF6B6B), size: 18),
                              SizedBox(width: 6),
                              Text(
                                deal.discount,
                                style: TextStyle(
                                  color: Color(0xFFFF6B6B),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 14),
                        Text(
                          deal.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                offset: Offset(0, 2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          deal.subtitle,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.95),
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ========== BODY CONTENT ==========
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 24),

                // ========== DESCRIPTION CARD ==========
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: MyColors.primary.withOpacity(0.1),
                          blurRadius: 16,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: MyColors.lightYellowCategories,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.description_outlined,
                                  color: MyColors.titleOrange, size: 20),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'About this Deal',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: MyColors.text,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Text(
                          deal.description,
                          style: TextStyle(
                            fontSize: 15,
                            color: MyColors.text.withOpacity(0.75),
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),


                // ========== DEAL INFO ROW ==========
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildInfoTile(
                          icon: Icons.discount_outlined,
                          label: 'Discount',
                          value: deal.discount,
                          iconColor: Color(0xFFFF6B6B),
                          bgColor: Color(0xFFFFEDED),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _buildInfoTile(
                          icon: Icons.check_circle_outline,
                          label: 'Status',
                          value: deal.isActive ? 'Active' : 'Expired',
                          iconColor: deal.isActive ? MyColors.success : MyColors.error,
                          bgColor: deal.isActive ? Color(0xFFE8F5E9) : Color(0xFFFFEBEE),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _buildInfoTile(
                          icon: Icons.euro,
                          label: 'Price',
                          value: '€${deal.price}',
                          iconColor: Color(0xFFFF6B6B),
                          bgColor: Color(0xFFFFEDED),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 12),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: _buildInfoTile(
                    icon: Icons.calendar_today_outlined,
                    label: 'Deal Posted',
                    value:
                    '${deal.createdAt.day} / ${deal.createdAt.month} / ${deal.createdAt.year}',
                    iconColor: MyColors.titleOrange,
                    bgColor: MyColors.lightYellowCategories,
                    fullWidth: true,
                  ),
                ),

                SizedBox(height: 24),

                // ========== TERMS CARD ==========
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: MyColors.primary.withOpacity(0.15),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: MyColors.primary.withOpacity(0.08),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Color(0xFFFFEDED),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.info_outline,
                                  color: Color(0xFFFF6B6B), size: 20),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Terms & Conditions',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: MyColors.text,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        _buildTermRow('Valid on selected items only'),
                        _buildTermRow('Cannot be combined with other offers'),
                        _buildTermRow('Limited time offer, while stocks last'),
                        _buildTermRow('Discount applied at checkout automatically'),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),

      // ========== BOTTOM GRAB DEAL BUTTON ==========
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(
          color: MyColors.background,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: deal.isActive ? () async{
              CartItemModel newitem=CartItemModel(
                itemId: deal.id,
                itemType:'deal',
                itemName: deal.title,
                itemPrice: deal.price,
                quantity: 1,
                itemImage: deal.imageUrl,
                extraCheese: false,
                totalPrice: double.tryParse(deal.price??'0') ?? 0.0,

              );
              final success=await cartViewModel.addToCart(newitem, context);
              if(success){
                Utils.flushToastSuccess(context, "");
              }else{
                Utils.flushToastError(context, '');
              }

            } : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFFF6B6B),
              disabledBackgroundColor: Colors.grey.shade300,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 6,
              shadowColor: Color(0xFFFF6B6B).withOpacity(0.4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart, size: 22),
                SizedBox(width: 10),
                Text(
                  deal.isActive ? 'Add To Cart' : 'Deal Expired',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color bgColor,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: EdgeInsets.all(10), // ✅ reduced from 16
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // ✅ don't stretch row
        children: [
          Container(
            padding: EdgeInsets.all(7), // ✅ reduced from 8
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: iconColor, size: 16), // ✅ reduced from 20
          ),
          SizedBox(width: 8),
          Flexible( // ✅ key fix — was Column with no constraint
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10, // ✅ reduced from 12
                    color: MyColors.text.withOpacity(0.5),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12, // ✅ reduced from 15
                    fontWeight: FontWeight.bold,
                    color: MyColors.text,
                  ),
                  overflow: TextOverflow.ellipsis, // ✅ prevents overflow
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermRow(String term) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 5),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Color(0xFFFF6B6B),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              term,
              style: TextStyle(
                fontSize: 14,
                color: MyColors.text.withOpacity(0.7),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
