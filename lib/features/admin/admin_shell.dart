import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/state/theme_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/models/user.dart';
import '../../data/repos/order_repo.dart';
import 'admin_ui.dart';
import 'web_skin.dart';
import 'customers_view.dart';
import 'promotions_view.dart';
import 'stock_view.dart';
import 'dashboard_view.dart';
import 'insights_view.dart';
import 'menu_admin_view.dart';
import 'orders_admin_view.dart';
import 'riders_admin_view.dart';
import 'settings_admin_view.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;
  final _orders = OrderRepo();
  late final Stream<List<AppOrder>> _stream = _orders.watchAll(limit: 1000);

  static const _sections = [
    (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Home'),
    (Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Orders'),
    (Icons.restaurant_menu_outlined, Icons.restaurant_menu_rounded, 'Menu'),
    (Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'Stock'),
    (Icons.insights_outlined, Icons.insights_rounded, 'Insights'),
    (Icons.groups_outlined, Icons.groups_rounded, 'Customers'),
    (Icons.local_offer_outlined, Icons.local_offer_rounded, 'Promotions'),
    (Icons.two_wheeler_outlined, Icons.two_wheeler_rounded, 'Riders'),
    (Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant!;
    final session = context.watch<SessionController>();
    final theme = context.watch<ThemeController>();
    final wide = MediaQuery.sizeOf(context).width >= 860;
    final isSuper = session.user?.role == UserRole.superAdmin;
    final t = Theme.of(context);

    return StreamBuilder<List<AppOrder>>(
      stream: _stream,
      builder: (context, snap) {
        final orders = snap.data ?? const <AppOrder>[];
        final newCount = orders
            .where((o) => o.status == OrderStatus.placed)
            .length;
        final loading = !snap.hasData && !snap.hasError;

        final pages = <Widget>[
          DashboardView(orders: orders, loading: loading, error: snap.error),
          OrdersAdminView(orders: orders, loading: loading, error: snap.error),
          const MenuAdminView(),
          const StockView(),
          InsightsView(orders: orders, loading: loading, error: snap.error),
          CustomersView(orders: orders, loading: loading, error: snap.error),
          PromotionsView(orders: orders),
          const RidersAdminView(),
          const SettingsAdminView(),
        ];

        final actions = [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(
              t.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () => theme.setMode(
              t.brightness == Brightness.dark
                  ? ThemeMode.light
                  : ThemeMode.dark,
            ),
          ),
          if (!isSuper)
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout_rounded),
              onPressed: () async {
                if (await confirm(
                  context,
                  'Sign out?',
                  'You can sign back in any time.',
                  action: 'Sign out',
                )) {
                  if (context.mounted) {
                    final s = context.read<SessionController>();
                    final tenant = context.read<TenantController>();
                    await s.signOut();
                    await tenant.leave();
                  }
                }
              },
            ),
        ];

        Widget ordersIcon(bool selected) => Badge(
          isLabelVisible: newCount > 0,
          label: Text('$newCount'),
          child: Icon(selected ? _sections[1].$2 : _sections[1].$1),
        );

        final body = AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
        );

        if (wide) {
          final entries = [
            for (var i = 0; i < _sections.length; i++)
              NavEntry(
                _sections[i].$1,
                _sections[i].$2,
                _sections[i].$3,
                badge: i == 1 ? newCount : 0,
              ),
          ];
          return Scaffold(
            body: Row(
              children: [
                AdminSidebar(
                  brandName: r.name,
                  brandLogoUrl: r.logoUrl,
                  brandColor: t.colorScheme.primary,
                  entries: entries,
                  selected: _index,
                  onSelect: (i) => setState(() => _index = i),
                  userName: session.user?.name.isNotEmpty == true
                      ? session.user!.name
                      : (session.user?.email ?? ''),
                  userRole: isSuper ? 'Platform owner' : 'Restaurant owner',
                  onSignOut: isSuper ? null : () => _signOut(context),
                  onBack: isSuper ? () => _leave(context) : null,
                ),
                Expanded(
                  child: Column(
                    children: [
                      _TopBar(
                        title: _sections[_index].$3,
                        restaurantName: r.name,
                        isOpen: r.isOpen,
                        newCount: newCount,
                        onOrders: () => setState(() => _index = 1),
                        dark: t.brightness == Brightness.dark,
                        onTheme: () => theme.setMode(
                          t.brightness == Brightness.dark
                              ? ThemeMode.light
                              : ThemeMode.dark,
                        ),
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            leading: isSuper
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => _leave(context),
                  )
                : null,
            title: Text(_index == 0 ? r.name : _sections[_index].$3),
            actions: actions,
          ),
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index < 4 ? _index : 4,
            onDestinationSelected: (i) {
              if (i < 4) {
                setState(() => _index = i);
              } else {
                _more(context);
              }
            },
            destinations: [
              for (var i = 0; i < 4; i++)
                NavigationDestination(
                  icon: i == 1 ? ordersIcon(false) : Icon(_sections[i].$1),
                  selectedIcon: i == 1 ? ordersIcon(true) : Icon(_sections[i].$2),
                  label: _sections[i].$3,
                ),
              const NavigationDestination(
                icon: Icon(Icons.apps_rounded),
                selectedIcon: Icon(Icons.apps_rounded),
                label: 'More',
              ),
            ],
          ),
        );
      },
    );
  }

  /// Phone layout: the sections that do not fit in the bottom bar.
  Future<void> _more(BuildContext context) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 4; i < _sections.length; i++)
            ListTile(
              leading: Icon(_sections[i].$2),
              title: Text(_sections[i].$3, style: const TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.pop(context, i),
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (picked != null && mounted) setState(() => _index = picked);
  }

  Future<void> _signOut(BuildContext context) async {
    if (await confirm(
      context,
      'Sign out?',
      'You can sign back in any time.',
      action: 'Sign out',
    )) {
      if (context.mounted) {
        final s = context.read<SessionController>();
        final tenant = context.read<TenantController>();
        await s.signOut();
        await tenant.leave();
      }
    }
  }

  /// Super admins return to the restaurant list.
  void _leave(BuildContext context) {
    context.read<TenantController>().leave();
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.restaurantName,
    required this.isOpen,
    required this.newCount,
    required this.onOrders,
    required this.dark,
    required this.onTheme,
  });
  final String title;
  final String restaurantName;
  final bool isOpen;
  final int newCount;
  final VoidCallback onOrders;
  final bool dark;
  final VoidCallback onTheme;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.55);
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          Text(
            restaurantName,
            style: t.textTheme.bodyMedium?.copyWith(
              color: muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.chevron_right_rounded, size: 18, color: muted),
          ),
          Text(
            title,
            style: t.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: softCard(context, radius: 30),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 9,
                  color: isOpen ? Colors.green : t.colorScheme.error,
                ),
                const SizedBox(width: 7),
                Text(
                  isOpen ? 'Accepting orders' : 'Closed',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: isOpen ? Colors.green.shade600 : t.colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: newCount > 0 ? '$newCount new orders' : 'No new orders',
            onPressed: onOrders,
            icon: Badge(
              isLabelVisible: newCount > 0,
              label: Text('$newCount'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: onTheme,
          ),
        ],
      ),
    );
  }
}
