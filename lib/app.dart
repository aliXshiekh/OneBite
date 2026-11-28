import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'features/admin/web_skin.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'core/brand/app_brand.dart';
import 'core/brand/build_config.dart';
import 'core/state/assistant_controller.dart';
import 'core/state/cart_controller.dart';
import 'core/state/catalog_controller.dart';
import 'core/state/favorites_controller.dart';
import 'core/state/inbox_controller.dart';
import 'core/state/session_controller.dart';
import 'core/state/tenant_controller.dart';
import 'core/state/theme_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/common.dart';
import 'data/models/user.dart';
import 'features/admin/admin_shell.dart';
import 'features/admin/super_admin_shell.dart';
import 'features/auth/login_view.dart';
import 'features/auth/restaurant_entry_view.dart';
import 'features/customer/customer_shell.dart';
import 'features/rider/rider_shell.dart';
import 'firebase_options.dart';

/// Which product the binary is: the customer/rider mobile app, or the
/// restaurant/platform admin panel (web).
enum AppMode { mobile, adminPanel }

Future<void> bootstrap(AppMode mode) async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // The key is optional: the assistant falls back to menu-based answers.
  }
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Local QA: flutter run --dart-define=USE_EMULATOR=<host>  (never set in releases)
  const emulatorHost = String.fromEnvironment('USE_EMULATOR');
  if (emulatorHost.isNotEmpty) {
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8085);
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9199);
  }
  runApp(NiwalaApp(mode: mode));
}

class NiwalaApp extends StatelessWidget {
  const NiwalaApp({super.key, required this.mode});
  final AppMode mode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()..load()),
        ChangeNotifierProvider(create: (_) => TenantController()..restore()),
        ChangeNotifierProxyProvider<TenantController, SessionController>(
          create: (c) => SessionController(c.read<TenantController>()),
          update: (_, _, s) => s!,
        ),
        ChangeNotifierProvider(create: (_) => CatalogController()),
        ChangeNotifierProvider(create: (_) => CartController()),
        ChangeNotifierProvider(create: (_) => AssistantController()),
        ChangeNotifierProvider(create: (_) => FavoritesController()),
        ChangeNotifierProvider(create: (_) => InboxController()),
      ],
      child: _Themed(mode: mode),
    );
  }
}

class _Themed extends StatelessWidget {
  const _Themed({required this.mode});
  final AppMode mode;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final tenant = context.watch<TenantController>();
    final r = tenant.restaurant;
    final brand = r?.primary ?? AppTheme.defaultBrand;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: r?.name ?? AppBrand.name,
      themeMode: theme.mode,
      theme: AppTheme.build(Brightness.light, brand: brand, accent: r?.secondary),
      darkTheme: AppTheme.build(Brightness.dark, brand: brand, accent: r?.secondary),
      builder: kWebSkin ? (context, child) => WebBackdrop(child: child ?? const SizedBox()) : null,
      home: _Root(mode: mode),
    );
  }
}

/// Decides what to show from the current auth + restaurant state.
class _Root extends StatefulWidget {
  const _Root({required this.mode});
  final AppMode mode;

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    // Opening onebite://r/CODE (e.g. from a QR scanned with the camera app)
    // takes the customer straight into that restaurant.
    if (!kIsWeb && widget.mode == AppMode.mobile) {
      try {
        final links = AppLinks();
        links.getInitialLink().then(_openLink).catchError((_) {});
        _links = links.uriLinkStream.listen(_openLink, onError: (_) {});
      } catch (_) {}
    }
  }

  void _openLink(Uri? uri) {
    if (uri == null || !mounted) return;
    if (AppBrand.acceptedSchemes.contains(uri.scheme) && uri.host == 'r' || uri.pathSegments.contains('r')) {
      final tenant = context.read<TenantController>();
      final session = context.read<SessionController>();
      if (session.user?.isStaff == true) return;
      tenant.joinByCode(uri.toString());
    }
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final tenant = context.watch<TenantController>();
    Widget entryView() => BuildConfig.isDedicated ? const _DedicatedLoad() : const RestaurantEntryView();
    final catalog = context.read<CatalogController>();
    final cart = context.read<CartController>();

    // Keep menu + cart bound to the active restaurant.
    final rid = tenant.restaurant?.id;
    final uid = session.user?.uid;
    final inbox = context.read<InboxController>();
    final favorites = context.read<FavoritesController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      catalog.bind(uid == null ? null : rid); // menu rules need a signed-in user
      cart.bind(rid);
      inbox.bind(uid);
      favorites.bind(uid, rid);
    });

    if (session.loading || tenant.loading) return const _Splash();

    final user = session.user;
    final admin = widget.mode == AppMode.adminPanel;

    if (user == null) {
      if (admin) return const LoginView(staffOnly: true);
      return tenant.hasRestaurant ? const LoginView() : entryView();
    }

    switch (user.role) {
      case UserRole.superAdmin:
        return tenant.hasRestaurant ? const AdminShell() : const SuperAdminShell();
      case UserRole.admin:
        return tenant.hasRestaurant ? const AdminShell() : const _Splash();
      case UserRole.rider:
        if (admin) return _WrongApp('Riders use the ${AppBrand.name} mobile app.');
        return tenant.hasRestaurant ? const RiderShell() : const _Splash();
      case UserRole.customer:
        if (admin) return _WrongApp('This panel is for restaurant staff. Customers use the ${AppBrand.name} mobile app.');
        return tenant.hasRestaurant ? const CustomerShell() : entryView();
    }
  }
}

/// Dedicated app that could not reach its restaurant (offline, disabled...).
class _DedicatedLoad extends StatelessWidget {
  const _DedicatedLoad();

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TenantController>();
    return Scaffold(
      body: EmptyView(
        icon: Icons.wifi_off_rounded,
        title: 'Could not open the restaurant',
        message: t.loadError ?? 'Please check your connection and try again.',
        action: FilledButton(onPressed: () => t.loadDedicated(), child: const Text('Try again')),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant;
    return Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (r != null && r.logoUrl.isNotEmpty)
            SizedBox(width: 96, height: 96, child: NetImage(r.logoUrl, radius: 24))
          else
            AppBrand.logo(size: 84),
          const SizedBox(height: 24),
          const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.6)),
        ]),
      ),
    );
  }
}

class _WrongApp extends StatelessWidget {
  const _WrongApp(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: EmptyView(
          icon: Icons.phone_iphone_rounded,
          title: 'Wrong app',
          message: message,
          action: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
            onPressed: () => context.read<SessionController>().signOut(),
            child: const Text('Sign out'),
          ),
        ),
      );
}
