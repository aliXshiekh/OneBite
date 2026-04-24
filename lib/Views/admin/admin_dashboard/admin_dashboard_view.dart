import 'package:flutter/material.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/Views/admin/admin_theme.dart';


class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  static const List<Map<String, dynamic>> _adminItems = [
    {
      'title': 'Manage Orders',
      'subtitle': 'Manage customer orders',
      'icon': Icons.receipt_long,
      'route': RouteName.activeOrders,
      'color1': Color(0xFF6A1B9A),
      'color2': Color(0xFFAB47BC),
    },
    {
      'title': 'Todays completed orders ',
      'subtitle': 'Calculate the order history',
      'icon': Icons.done_all,
      'route': RouteName.todaysOrders,
      'color1': Color(0xFF6A1B9A),
      'color2': Color(0xFFAB47BC),
    },
    {
      'title': 'Add Pizza',
      'subtitle': 'Manage pizza menu',
      'icon': Icons.local_pizza,
      'route': RouteName.addPizza,
      'color1': Color(0xFFFF6B6B),
      'color2': Color(0xFFFF8E53),
    },
    {
      'title': 'Add Burger',
      'subtitle': 'Manage burger menu',
      'icon': Icons.lunch_dining,
      'route': RouteName.addBurger,
      'color1': Color(0xFFD88C4A),
      'color2': Color(0xFFEF6C00),
    },
    {
      'title': 'Add Drink',
      'subtitle': 'Manage drinks menu',
      'icon': Icons.local_drink,
      'route': RouteName.addDrink,
      'color1': Color(0xFF29B6F6),
      'color2': Color(0xFF0288D1),
    },
    {
      'title': 'Add Dessert',
      'subtitle': 'Manage desserts menu',
      'icon': Icons.icecream,
      'route': RouteName.addDesert,
      'color1': Color(0xFFEC407A),
      'color2': Color(0xFFC2185B),
    },
    {
      'title': 'Add Deal',
      'subtitle': 'Manage special deals',
      'icon': Icons.local_offer,
      'route': RouteName.addDeals,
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
          Positioned(
            bottom: -80,
            left: -40,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AdminColors.accent2.withOpacity(0.06),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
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
                            boxShadow: [
                              BoxShadow(
                                color:
                                AdminColors.accent1.withOpacity(0.08),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(Icons.arrow_back,
                              color: AdminColors.textPrimary, size: 20),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin Dashboard',
                              style: TextStyle(
                                color: AdminColors.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.3,
                              ),
                            ),
                            Text(
                              'Manage your restaurant',
                              style: TextStyle(
                                  color: AdminColors.textSecondary,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AdminColors.accent1,
                              AdminColors.accent2
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color:
                              AdminColors.accent1.withOpacity(0.3),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.verified,
                                color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Admin',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),

                // Stats row
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AdminColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AdminColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: AdminColors.accent1.withOpacity(0.08),
                          blurRadius: 16,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat('5', 'Categories'),
                        _buildDivider(),
                        _buildStat('Active', 'Status'),
                        _buildDivider(),
                        _buildStat('Ali', 'Admin'),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 24),

                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      Text(
                        'ORDER MANAGEMENT',
                        style: TextStyle(
                          color: AdminColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      SizedBox(height: 14),
                      _buildMenuCard(context, _adminItems[0]), // Active Orders
                      _buildMenuCard(context, _adminItems[1]),
                      SizedBox(height: 24),
                      
                      Text(
                        'MENU MANAGEMENT',
                        style: TextStyle(
                          color: AdminColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      SizedBox(height: 14),
                      // New horizontal bar for Update and Delete
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AdminColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AdminColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: AdminColors.accent1.withOpacity(0.08),
                              blurRadius: 16,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildActionTile(
                              context,
                              'Update Item',
                              Icons.edit,
                              RouteName.adminCategorySelection,
                             'update',
                            ),
                            _buildDivider(),
                            _buildActionTile(
                              context,
                              'Delete Item',
                              Icons.delete_forever,
                              RouteName.adminCategorySelection,
                              'delete',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24),
                      ..._adminItems.sublist(2).map((item) => _buildMenuCard(context, item)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(BuildContext context, String title, IconData icon, String route, String argument) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route, arguments: argument),
      child: Column(
        children: [
          Icon(icon, color: AdminColors.accent1, size: 24),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: AdminColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
      BuildContext context, Map<String, dynamic> item) {
    return GestureDetector(
    onTap: () => Navigator.pushNamed(context, item['route'], arguments: item['arguments']),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AdminColors.border),
          boxShadow: [
            BoxShadow(
              color: AdminColors.accent1.withOpacity(0.06),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [item['color1'], item['color2']],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: (item['color1'] as Color).withOpacity(0.35),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(item['icon'], color: Colors.white, size: 24),
            ),

            SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'],
                    style: TextStyle(
                      color: AdminColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    item['subtitle'],
                    style: TextStyle(
                        color: AdminColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),

            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AdminColors.inputFill,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AdminColors.border),
              ),
              child: Icon(Icons.arrow_forward_ios,
                  color: AdminColors.textSecondary, size: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: AdminColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 2),
        Text(
          label,
          style:
          TextStyle(color: AdminColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(width: 1, height: 36, color: AdminColors.border);
  }
}