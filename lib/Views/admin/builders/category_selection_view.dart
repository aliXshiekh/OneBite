import 'package:flutter/material.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/Views/admin/admin_theme.dart';

class CategorySelectionView extends StatelessWidget {
  final String mode; // 'update' or 'delete'

  const CategorySelectionView({super.key, required this.mode});

  static const List<Map<String, dynamic>> _categories = [
    {
      'title': 'Pizza',
      'icon': Icons.local_pizza,
      'category': 'pizza',
      'color1': Color(0xFFFF6B6B),
      'color2': Color(0xFFFF8E53),
    },
    {
      'title': 'Burger',
      'icon': Icons.lunch_dining,
      'category': 'burger',
      'color1': Color(0xFFD88C4A),
      'color2': Color(0xFFEF6C00),
    },
    {
      'title': 'Drink',
      'icon': Icons.local_drink,
      'category': 'drink',
      'color1': Color(0xFF29B6F6),
      'color2': Color(0xFF0288D1),
    },
    {
      'title': 'Dessert',
      'icon': Icons.icecream,
      'category': 'desert',
      'color1': Color(0xFFEC407A),
      'color2': Color(0xFFC2185B),
    },
    {
      'title': 'Deal',
      'icon': Icons.local_offer,
      'category': 'deal',
      'color1': Color(0xFF66BB6A),
      'color2': Color(0xFF388E3C),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.bg,
      body: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AdminColors.accent1.withOpacity(0.1),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AdminColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AdminColors.border),
                          ),
                          child: Icon(Icons.arrow_back, color: AdminColors.textPrimary, size: 20),
                        ),
                      ),
                      SizedBox(width: 16),
                      Text(
                        'Select Category',
                        style: TextStyle(
                          color: AdminColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Choose a category to ${mode == 'update' ? 'update' : 'delete'} items from',
                    style: TextStyle(color: AdminColors.textSecondary, fontSize: 14),
                  ),
                ),
                SizedBox(height: 24),
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            RouteName.adminItemList,
                            arguments: {'category': cat['category'], 'mode': mode},
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AdminColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AdminColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: AdminColors.accent1.withOpacity(0.06),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [cat['color1'], cat['color2']],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(cat['icon'], color: Colors.white, size: 28),
                              ),
                              SizedBox(height: 12),
                              Text(
                                cat['title'],
                                style: TextStyle(
                                  color: AdminColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
