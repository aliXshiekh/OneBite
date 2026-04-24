import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Views/Home_screens/addto_cart_view.dart';
import 'package:onebite/Views/Home_screens/favourite_view.dart';
import 'package:onebite/Views/Home_screens/home_content_view.dart';
import 'package:onebite/Views/Home_screens/profile_view.dart';
import 'package:provider/provider.dart';

import '../../ViewModels/chatbot_viewModel.dart';
import '../../ViewModels/profile_viewModel.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProfileViewModel>(context, listen: false).loadUserData();
    });
  }

  int _selectedItems=0;

  final List<Widget>_screens=[
    HomeContentView(),
    CartView(),
    FavouriteView(),
    ProfileView(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:_screens[_selectedItems],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedItems,
          onTap: (index){
            setState(() {
              _selectedItems=index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: MyColors.primary,
          unselectedItemColor: MyColors.text,
          unselectedLabelStyle: TextStyle(color: MyColors.text),
          items: [
        BottomNavigationBarItem(icon: Icon(Icons.home,),label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.add_shopping_cart,),label: 'Cart'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_outline,),label: 'Favourite'),
        BottomNavigationBarItem(icon: Icon(Icons.person,),label: 'Profile'),
      ]),
    );
  }
}
