import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:onebite/ViewModels/CartItem_viewModel.dart';
import 'package:onebite/ViewModels/admin/addBurger_viewModel.dart';
import 'package:onebite/ViewModels/admin/addDeal_viewModel.dart';
import 'package:onebite/ViewModels/admin/addDesert_viewModel.dart';
import 'package:onebite/ViewModels/admin/addDrink_viewModel.dart';
import 'package:onebite/ViewModels/admin/addPizza_viewModel.dart';
import 'package:onebite/ViewModels/auth_viewModel.dart';
import 'package:onebite/ViewModels/chatbot_viewModel.dart';
import 'package:onebite/ViewModels/notification_viewModel.dart';
import 'package:onebite/ViewModels/order_viewModel.dart';
import 'package:onebite/ViewModels/profile_viewModel.dart';
import 'package:onebite/ViewModels/admin/menuManagement_viewModel.dart';
import 'package:onebite/firebase_options.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/ViewModels/favouriteItems_viewModel.dart';
import 'package:onebite/ViewModels/search_viewModel.dart';
import 'package:onebite/ViewModels/chat_viewModel.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('BG Notification: ${message.notification?.title}');
}
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  String initialRoute = RouteName.login;
  final user = FirebaseAuth.instance.currentUser;

  if (user != null) {
    try {
      // Force fetch role from Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 10));

      if (userDoc.exists) {
        final role = userDoc.data()?['role'];
        if (role == 'rider') {
          initialRoute = RouteName.riderDashboard;
        } else {
          initialRoute = RouteName.home;
        }
      } else {
        // If user document doesn't exist, we fallback to login to be safe, 
        // or home if we assume they are a new user.
        initialRoute = RouteName.home;
      }
    } catch (e) {
      debugPrint("Startup Error: $e");
      // On error, let the internal auth state handle it or go to login
      initialRoute = RouteName.login;
    }
  }

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});


  @override
  Widget build(BuildContext context) {
    return MultiProvider(providers: [
      ChangeNotifierProvider(create: (_)=>AuthViewModel()),
      ChangeNotifierProvider(create: (_)=>AddDealsViewModel()),
      ChangeNotifierProvider(create: (_)=>AddpizzaViewmodel()),
      ChangeNotifierProvider(create: (_)=>AddburgerViewmodel()),
      ChangeNotifierProvider(create: (_)=>AddDrinkViewModel()),
      ChangeNotifierProvider(create: (_)=>CartViewModel()),
      ChangeNotifierProvider(create: (_)=>FavoritesViewModel()),
      ChangeNotifierProvider(create: (_)=>AddDesertViewModel()),
      ChangeNotifierProvider(create: (_)=>ProfileViewModel()),
      ChangeNotifierProvider(create: (_)=>OrderViewModel()),
      ChangeNotifierProvider(create: (_)=>NotificationViewModel()),
      ChangeNotifierProvider(create: (_)=>SearchViewModel()),
      ChangeNotifierProvider(create: (_)=>MenuManagementViewModel()),
      ChangeNotifierProvider(create: (_)=>ChatbotViewModel()),
      ChangeNotifierProvider(create: (_)=>ChatViewModel()),
      //ChangeNotifierProvider(create: (_)=>PizzaDetailViewModel()),

    ],
    child:MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: initialRoute,
      routes: RouteName.routes,
      onGenerateRoute: RouteName.onGenerateRoute,
    ),

    );

  }
}

