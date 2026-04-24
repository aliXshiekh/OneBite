import 'package:flutter/material.dart';
import 'package:onebite/Models/dealsModel.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/ViewModels/admin/addDeal_viewModel.dart';
import 'package:onebite/ViewModels/profile_viewModel.dart';
import 'package:provider/provider.dart';
import 'package:onebite/ViewModels/notification_viewModel.dart';


class HomeContentView extends StatefulWidget {
  const HomeContentView({super.key});

  @override
  State<HomeContentView> createState() => _HomeContentViewState();
}

class _HomeContentViewState extends State<HomeContentView> {
  late Stream<List<DealsModel>> _dealsStream;

  @override
  void initState() {
    super.initState();
    _dealsStream = Provider.of<AddDealsViewModel>(context, listen: false).fetchdeals();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProfileViewModel>(context, listen: false).loadUserData();

      // Initialize FCM and Start listening for the unseen count
      final vModel = Provider.of<NotificationViewModel>(context, listen: false);
      vModel.initNotifications();
      vModel.listenToNotifications();
    });
  }


  Widget _defaultAvatar(String? name) {
    return Container(
      color: MyColors.lightYellowCategories,
      child: Center(
        child: Text(
          name != null && name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: MyColors.primary,
          ),
        ),
      ),
    );
  }
  final List<Map<String, String>> Categories = [
    {'name': 'Pizza', 'image': 'assets/pizza_image.png', 'path': RouteName.pizza},
    {'name': 'Burger', 'image': 'assets/top_pic.png', 'path': RouteName.burger},
    {'name': 'Drinks', 'image': 'assets/drink_image.png','path':RouteName.drinks},
    {'name': 'Deserts', 'image': 'assets/dessert_image.png','path':RouteName.desert},

  ];


  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<AddDealsViewModel>(context);
    final profileViewModel=Provider.of<ProfileViewModel>(context);
    final notificationViewModel=Provider.of<NotificationViewModel>(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final screenwidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: MyColors.background,
      body: SafeArea(
        top: true,
        child: Column(
          children: [
            // ========== ENHANCED HEADER ==========
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFD97D),
                    Color(0xFFFFE5A0),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFFFD97D).withOpacity(0.3),
                    blurRadius: 15,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: (){
                          Navigator.pushNamed(context, RouteName.Profile);
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ]
                          ),
                          child: ClipOval(
                            child: profileViewModel.isUploadingImage
                                ? Center(
                              child: CircularProgressIndicator(
                                  color: MyColors.primary, strokeWidth: 2),
                            )
                                : (profileViewModel.user?.profileImageUrl != null &&
                                profileViewModel.user!.profileImageUrl!.isNotEmpty)
                                ? Image.network(
                              profileViewModel.user!.profileImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _defaultAvatar(profileViewModel.user?.name),
                            )
                                : _defaultAvatar(profileViewModel.user?.name),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back',
                            style: TextStyle(
                              color: MyColors.text.withOpacity(0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            profileViewModel.user?.name ?? 'Welcome',
                            style: TextStyle(
                              color: MyColors.text,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Cart Button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () {
                            Navigator.pushNamed(context, RouteName.cartView);
                          },
                          icon: Icon(
                            Icons.shopping_cart_outlined,
                            color: MyColors.titleOrange,
                            size: 22,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      // Notification Button
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () {
                            Navigator.pushNamed(context, RouteName.notificationView);
                          },
                          icon: Badge(
                            label: Text(notificationViewModel.unseencount.toString()),
                            isLabelVisible: notificationViewModel.unseencount>0,

                            child: Icon(
                              Icons.notifications_outlined,
                              color: MyColors.titleOrange,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ========== SCROLLABLE CONTENT ==========
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // ========== HERO IMAGE WITH ENHANCED GRADIENT ==========
                    Container(
                        width: double.infinity,
                        height: screenHeight * 0.30,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFFFD97D),
                              Color(0xFFFFE9B8),
                              Color(0xFFFFFFFF),
                            ],
                            stops: [0.0, 0.5, 1.0],
                          ),
                        ),
                        child: Image.asset(
                          'assets/top_pic.png',
                          height: screenHeight * 0.35,
                          width: screenwidth * 0.50,
                          fit: BoxFit.contain,
                        ),
                      ),
                    
                    // ========== SEARCH BAR (NEW) ==========
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: MyColors.primary.withOpacity(0.15),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          readOnly: true,
                          onTap: () {
                            Navigator.pushNamed(context, RouteName.searchView);
                          },
                          decoration: InputDecoration(
                            hintText: 'Search special deals...',
                            hintStyle: TextStyle(
                              color: MyColors.text.withOpacity(0.4),
                              fontSize: 15,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: MyColors.titleOrange,
                              size: 24,
                            ),
                            suffixIcon: Container(
                              margin: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [MyColors.titleOrange, MyColors.primary],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.tune,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ),

                      Column(
                        children: [
                          // ========== CATEGORIES SECTION ==========
                          Padding(
                            padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Categories',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: MyColors.text,
                                    fontSize: 24,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Container(
                                  width: 40,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [MyColors.titleOrange, MyColors.primary],
                                    ),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // ========== SCALABLE & ATTRACTIVE CATEGORIES SECTION ==========
                          SizedBox(
                            height: 160,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              physics: BouncingScrollPhysics(),
                              padding: EdgeInsets.symmetric(horizontal: 20),
                              itemCount: Categories.length,
                              itemBuilder: (context, index) {
                                bool isLast = index == Categories.length - 1;
                                return _AnimatedCategoryCard(
                                  category: Categories[index],
                                  isLast: isLast,
                                );
                              },
                            ),
                          ),

                          SizedBox(height: 32),

                          // ========== SPECIAL DEALS HEADER ==========
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [MyColors.titleRed, Color(0xFFFF8A80)],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.local_fire_department,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Special Deals',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: MyColors.text,
                                        fontSize: 24,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ],
                                ),
                                TextButton(
                                  onPressed: () {},
                                  style: TextButton.styleFrom(
                                    backgroundColor: MyColors.lightYellowCategories,
                                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: Text(
                                    'See more',
                                    style: TextStyle(
                                      color: MyColors.titleOrange,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 16),

                          // ========== DEALS STREAM ==========
                          StreamBuilder(
                            stream: _dealsStream,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return Container(
                                  height: 200,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: MyColors.primary,
                                    ),
                                  ),
                                );
                              }
                              if (snapshot.hasError) {
                                return Container(
                                  height: 180,
                                  child: Center(
                                    child: Text(
                                      'Error loading Deals',
                                      style: TextStyle(color: MyColors.error),
                                    ),
                                  ),
                                );
                              }
                              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                return Container(
                                  height: 180,
                                  child: Center(
                                    child: Text(
                                      'No deals available',
                                      style: TextStyle(
                                        color: MyColors.text.withOpacity(0.6),
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              List<DealsModel> deals = snapshot.data!;
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: BouncingScrollPhysics(),
                                child: IntrinsicHeight(
                                  child: Row(
                                    children: deals.map((deal) => _buildDealCard(deal)).toList(),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),

                    SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: (){
        Navigator.pushNamed(context, RouteName.chatbotView);
      },
      backgroundColor: MyColors.primary,
        child: const Icon(Icons.chat_bubble_outline,color: Colors.white,),
      ),
    );
  }

  // ========== ENHANCED DEAL CARD ==========
  Widget _buildDealCard(DealsModel deal) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 340,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFF6B6B),
                Color(0xFFFF8E53),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFF6B6B).withOpacity(0.4),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title row with discount badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        deal.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.2),
                              offset: Offset(0, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8),
                    // Discount badge inline — no Positioned needed
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        deal.discount,
                        style: TextStyle(
                          color: Color(0xFFFF6B6B),
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 6),

                Text(
                  deal.subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 4),

                Text(
                  deal.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 12,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 10),

                // Price + discount tag
                Row(
                  children: [
                    Text(
                      '€${deal.price}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        deal.discount,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                // Grab Deal button
                SizedBox(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        RouteName.dealsDeatail,
                        arguments: deal,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Color(0xFFFF6B6B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      elevation: 4,
                      shadowColor: Colors.black.withOpacity(0.2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Grab Deal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ========== MICRO-ANIMATED CATEGORY CARD ==========
class _AnimatedCategoryCard extends StatefulWidget {
  final Map<String, String> category;
  final bool isLast;

  const _AnimatedCategoryCard({Key? key, required this.category, required this.isLast}) : super(key: key);

  @override
  State<_AnimatedCategoryCard> createState() => _AnimatedCategoryCardState();
}

class _AnimatedCategoryCardState extends State<_AnimatedCategoryCard> {
  bool _isTapped = false;

  Color _getCategoryColor(String? name) {
    switch (name) {
      case 'Pizza': return Color(0xFFFF6B6B);
      case 'Burger': return Color(0xFFD88C4A);
      case 'Drinks': return Color(0xFF29B6F6);
      case 'Deserts': return Color(0xFFEC407A);
      default: return MyColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(widget.category['name']);
    
    return GestureDetector(
      onTapDown: (_) => setState(() => _isTapped = true),
      onTapUp: (_) {
        setState(() => _isTapped = false);
        Navigator.pushNamed(context, widget.category['path']!);
      },
      onTapCancel: () => setState(() => _isTapped = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        margin: EdgeInsets.only(
          right: widget.isLast ? 0 : 20,
          bottom: 12,
          top: 4,
        ),
        width: 100, // Slightly narrower for more "active" look
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35), // More rounded corners
          boxShadow: [
            BoxShadow(
              color: categoryColor.withOpacity(_isTapped ? 0.15 : 0.12),
              blurRadius: _isTapped ? 10 : 20,
              offset: _isTapped ? Offset(0, 4) : Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Enhanced Icon Container
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.all(_isTapped ? 10 : 12),
              decoration: BoxDecoration(
                color: categoryColor.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(
                  color: categoryColor.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Image.asset(
                widget.category['image']!,
                width: 48,
                height: 48,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.fastfood,
                    size: 36,
                    color: categoryColor,
                  );
                },
              ),
            ),
            SizedBox(height: 12),
            // Text with subtle styling
            Text(
              widget.category['name']!,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 14,
                color: MyColors.text,
                letterSpacing: -0.2,
              ),
            ),
            // Tiny indicator dot
            SizedBox(height: 6),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: categoryColor.withOpacity(0.4),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

