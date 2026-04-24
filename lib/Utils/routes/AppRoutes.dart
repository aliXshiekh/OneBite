import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:onebite/Models/burgerModel.dart';
import 'package:onebite/Models/dealsModel.dart';
import 'package:onebite/Models/desertModel.dart';
import 'package:onebite/ViewModels/detail_screen/burger_detail_viewModel.dart';
import 'package:onebite/ViewModels/detail_screen/deals_detail_viewModel.dart';
import 'package:onebite/ViewModels/detail_screen/desert_detail_viewModel.dart';
import 'package:onebite/Views/Auth_screens/Login_View.dart';
import 'package:onebite/Views/Auth_screens/signup_view.dart';
import 'package:onebite/Views/Categories/Desserts_view.dart';
import 'package:onebite/Views/Categories/pizza_view.dart';
import 'package:onebite/Views/Home_screens/chatbot_view.dart';
import 'package:onebite/Views/Home_screens/profile/Contach%20us%20view.dart';
import 'package:onebite/Views/Home_screens/profile/Edit%20profile_view.dart';
import 'package:onebite/Views/Home_screens/Home_View.dart';
import 'package:onebite/Views/Home_screens/profile_view.dart';
import 'package:onebite/Views/Home_screens/search_view.dart';
import 'package:onebite/Views/admin/active_orders_view.dart';
import 'package:onebite/Views/admin/admin_dashboard/admin_dashboard_view.dart';
import 'package:onebite/Views/admin/builders/add_burger_view.dart';
import 'package:onebite/Views/detail_screens/burger_detail_view.dart';
import 'package:onebite/Views/detail_screens/deals_detail_view.dart';
import 'package:onebite/Views/detail_screens/desert_detail_view.dart';
import 'package:onebite/Views/rider/rider_profile_setup.dart';
import 'package:provider/provider.dart';
import 'package:onebite/Models/PizzaModel.dart';
import 'package:onebite/Models/addtoCartModel.dart';
import 'package:onebite/ViewModels/detail_screen/Pizza_Detail_viewModel.dart';
import 'package:onebite/Views/Categories/Burger_view.dart';
import 'package:onebite/Views/Categories/Drinks_view.dart';
import 'package:onebite/Views/Home_screens/addto_cart_view.dart';
import 'package:onebite/Views/Home_screens/favourite_view.dart';
import 'package:onebite/Views/Home_screens/profile/Chnage password view.dart';
import 'package:onebite/Views/Home_screens/profile/Delete Account view.dart';
import 'package:onebite/Views/Home_screens/profile/User Order view.dart';
import 'package:onebite/Views/admin/admin_auth/admin_login_view.dart';
import 'package:onebite/Views/admin/builders/add_deals_view.dart';
import 'package:onebite/Views/admin/builders/add_desert_view.dart';
import 'package:onebite/Views/admin/builders/add_drink_view.dart';
import 'package:onebite/Views/admin/builders/add_pizza_view.dart';
import 'package:onebite/Views/admin/todays_completed_orders_view.dart';
import 'package:onebite/Views/Home_screens/profile/order_tracking_view.dart';
import 'package:onebite/Views/checkout_screens/checkout_screen_view.dart';
import 'package:onebite/Views/detail_screens/Pizza_details_view.dart';
import 'package:onebite/Views/admin/builders/category_selection_view.dart';
import 'package:onebite/Views/admin/builders/admin_item_list_view.dart';
import 'package:onebite/Views/admin/builders/update_item_view.dart';
import 'package:onebite/ViewModels/admin/menuManagement_viewModel.dart';
import 'package:onebite/Views/Home_screens/Notification_view.dart';
import 'package:onebite/Views/rider/rider_login_view.dart';
import 'package:onebite/Views/rider/rider_otp_view.dart';
import 'package:onebite/Views/rider/rider_dashboard.dart';
import 'package:onebite/Views/rider/rider_orders_view.dart';
import 'package:onebite/Views/rider/rider_chat_list.dart';
import 'package:onebite/Views/chat/chat_screen.dart';

class RouteName {
  static const String adminLogin = 'adminLogin';
  static const String adminDashboard = 'adminDashboard';
  static const String activeOrders = 'activeOrders';
  static const String login = 'login';
  static const String signup = 'signup';
  static const String home = 'home';
  static const String pizza = 'pizza';
  static const String burger = 'burger';
  static const String addDeals = 'addDeals';
  static const String addPizza = 'addPizza';
  static const String addBurger = 'addBurger';
  static const String addDrink = 'addDrink';
  static const String addDesert = 'addDesert';
  static const String pizzaDetail = 'pizzadetail';
  static const String burgerDetail = 'burgerDetail';
  static const String desertDetail = 'desertDetail';
  static const String dealsDeatail = 'dealDeatail';
  static const String cartView = 'cartView';
  static const String checkout = 'checkout';
  static const String drinks = 'drinks';
  static const String desert = 'desert';
  static const String favorite = 'favoritr';
  static const String editProfile = 'editprofile';
  static const String changePassword = 'changePassword';
  static const String deleteAccount = 'deleteAccount';
  static const String contactUS = 'contactUs';
  static const String Profile = 'profile';
  static const String UserOrders = 'userOdes';
  static const String searchView = 'searchView';
  static const String todaysOrders = 'today order';
  static const String notificationView = 'Notificationview';
  static const String adminCategorySelection = 'adminCategorySelection';
  static const String adminItemList = 'adminItemList';
  static const String adminUpdateItem = 'adminUpdateItem';
  static const String chatbotView = 'chatbotView';
  static const String riderLogin = 'riderLogin';
  static const String riderOtp = 'riderOtp';
  static const String riderDashboard = 'riderDashboard';
  static const String chatScreen = 'chatScreen';
  static const String riderOrders = 'riderOrders';
  static const String riderChatList = 'riderChatList';
  static const String riderProfileSetup='riderProfileSetup';
  static const String orderTracking = 'orderTracking';

  static Map<String, WidgetBuilder> routes = {
    adminLogin: (context) => AdminLoginView(),
    adminDashboard: (context) => AdminDashboardView(),
    activeOrders: (context) => ActiveOrdersView(),
    login: (context) => LoginView(),
    signup: (context) => SignUpView(),
    home: (context) => HomeView(),
    pizza: (context) => PizzaView(),
    addDeals: (context) => AddDealsView(),
    addPizza: (context) => AddPizzaView(),
    addBurger: (context) => AddBurgerView(),
    addDrink: (context) => AddDrinkView(),
    addDesert: (context) => AddDesertView(),
    burger: (context) => BurgerView(),
    cartView: (context) => CartView(),
    drinks: (context) => DrinksView(),
    desert: (context) => DessertsView(),
    favorite: (context) => FavouriteView(),
    editProfile: (context) => EditProfileView(),
    changePassword: (context) => const ChangePasswordView(),
    deleteAccount: (context) => const DeleteAccountView(),
    contactUS: (context) => const ContactUsView(),
    Profile: (context) => ProfileView(),
    UserOrders: (context) => UserOrdersView(),
    searchView: (context) => SearchView(),
    todaysOrders: (context) => TodaysCompletedOrdersView(),
    notificationView: (context) => NotificationView(),
    chatbotView: (context) => ChatbotView(),
    riderLogin: (context) => const RiderLoginView(),
    riderOtp: (context) => const RiderOtpView(),
    riderDashboard: (context) => const RiderDashboard(),
    riderOrders: (context) => const RiderOrdersView(),
    riderChatList: (context) => const RiderChatList(),
    riderProfileSetup:(context)=>RiderProfileSetupView(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == pizzaDetail) {
      final PizzaModel pizza = settings.arguments as PizzaModel;
      return MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => PizzaDetailViewModel(),
          child: PizzaDetailsView(pizza: pizza),
        ),
      );
    }
    if (settings.name == burgerDetail) {
      final BurgerModel burger = settings.arguments as BurgerModel;
      return MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => BurgerDetailViewModel(),
          child: BurgerDetailView(burger: burger),
        ),
      );
    }
    if (settings.name == desertDetail) {
      final DesertModel desert = settings.arguments as DesertModel;
      return MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => DesertDetailViewModel(),
          child: DesertDetailView(desert: desert),
        ),
      );
    }
    if (settings.name == dealsDeatail) {
      final DealsModel deal = settings.arguments as DealsModel;
      return MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => DealDetailViewModel(),
          child: DealDetailView(deal: deal),
        ),
      );
    }

    if (settings.name == adminCategorySelection) {
      final String mode = settings.arguments as String;
      return MaterialPageRoute(builder: (_) => CategorySelectionView(mode: mode));
    }
    if (settings.name == adminItemList) {
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (_) => AdminItemListView(
          category: args['category'],
          mode: args['mode'],
        ),
      );
    }
    if (settings.name == adminUpdateItem) {
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (_) => UpdateItemView(
          item: args['item'],
          type: args['type'],
        ),
      );
    }

    if (settings.name == chatScreen) {
      final Map<String, dynamic> args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (_) => ChatScreen(
          otherUserId: args['otherUserId'],
          otherUserName: args['otherUserName'],
        ),
      );
    }

    if (settings.name == checkout) {
      final Map<String, dynamic> args = settings.arguments as Map<String, dynamic>;
      final double total = args['total'] as double;
      final List<CartItemModel> cartItems = args['cartItems'] as List<CartItemModel>;

      return MaterialPageRoute(
        builder: (context) => CheckoutView(
          total: total,
          cartItems: cartItems,
        ),
      );
    }

    if (settings.name == orderTracking) {
      final String orderId = settings.arguments as String;
      return MaterialPageRoute(
        builder: (_) => OrderTrackingView(orderId: orderId),
      );
    }

    return null;
  }
}