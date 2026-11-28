import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/brand/app_brand.dart';
import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/state/theme_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/demo/demo_seeder.dart';
import '../../data/repos/misc_repos.dart';
import 'admin_ui.dart';
import 'admin_widgets.dart';
import 'platform_overview_view.dart';
import 'web_skin.dart';

/// Platform owner view: onboard restaurants and open any of them to manage.
class SuperAdminShell extends StatefulWidget {
  const SuperAdminShell({super.key});

  @override
  State<SuperAdminShell> createState() => _SuperAdminShellState();
}

class _SuperAdminShellState extends State<SuperAdminShell> {
  final _repo = RestaurantRepo();
  late final Stream<List<Restaurant>> _stream = _repo.watchAll();
  final _search = TextEditingController();
  String _q = '';
  String _f = 'All';
  int _page = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _create(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _CreateRestaurantDialog(),
    );
  }

  Future<void> _demo(BuildContext context) async {
    final ok = await confirm(
      context,
      'Add demo restaurants?',
      'Creates 3 sample restaurants with logos, banners, categories and products, each with an owner login (password ${DemoSeeder.ownerPassword}). Safe to run again - existing ones are skipped.',
      action: 'Add demo data',
    );
    if (!ok || !context.mounted) return;
    showToast(context, 'Creating demo restaurants...');
    try {
      final log = await DemoSeeder.run();
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Demo data ready'),
            content: SelectableText(log.join('\n\n')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted)
        showToast(context, 'Could not add demo data: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final theme = context.watch<ThemeController>();
    final session = context.watch<SessionController>();
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final user = session.user;

    final entries = [
      const NavEntry(Icons.insights_outlined, Icons.insights_rounded, 'Overview'),
      const NavEntry(
        Icons.storefront_outlined,
        Icons.storefront_rounded,
        'Restaurants',
      ),
    ];
    const pageNames = ['Overview', 'Restaurants'];

    final content = StreamBuilder<List<Restaurant>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) return ErrorView(snap.error);
        if (!snap.hasData) return const Loading();
        final all = snap.data!;
        final list = all
            .where(
              (r) =>
                  (_q.isEmpty ||
                      r.name.toLowerCase().contains(_q) ||
                      r.code.toLowerCase().contains(_q)) &&
                  switch (_f) {
                    'Open' => r.isActive && r.isOpen,
                    'Closed' => r.isActive && !r.isOpen,
                    'Disabled' => !r.isActive,
                    _ => true,
                  },
            )
            .toList();
        final active = all.where((r) => r.isActive).length;
        final open = all.where((r) => r.isActive && r.isOpen).length;

        final stats = [
          KpiCard(
            icon: Icons.storefront_rounded,
            label: 'Restaurants',
            value: '${all.length}',
            color: t.colorScheme.primary,
            hint: 'On the platform',
            watermark: Icons.storefront_rounded,
          ),
          KpiCard(
            icon: Icons.verified_rounded,
            label: 'Active',
            value: '$active',
            color: const Color(0xFF16A34A),
            hint: '${all.length - active} disabled',
            watermark: Icons.verified_user_rounded,
          ),
          KpiCard(
            icon: Icons.door_front_door_rounded,
            label: 'Open right now',
            value: '$open',
            color: const Color(0xFFF59E0B),
            hint: 'Taking orders',
            watermark: Icons.schedule_rounded,
          ),
        ];

        return MaxWidth(
          width: 1240,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              wide ? 28 : 16,
              wide ? 28 : 16,
              wide ? 28 : 16,
              100,
            ),
            children: [
              PageHeader(
                title: 'Restaurants',
                subtitle:
                    'Onboard clients, manage their access and open any restaurant console.',
                artName: wide ? 'burger' : null,
                actions: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    onPressed: () => _demo(context),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text('Add demo data'),
                  ),
                  GradientButton(
                    label: 'New restaurant',
                    icon: Icons.add_business_rounded,
                    expand: false,
                    height: 48,
                    onPressed: () => _create(context),
                  ),
                ],
              ),
              if (wide)
                Row(
                  children: [
                    for (var i = 0; i < stats.length; i++) ...[
                      if (i > 0) const SizedBox(width: 16),
                      Expanded(child: stats[i]),
                    ],
                  ],
                )
              else
                for (final k in stats) ...[k, const SizedBox(height: 12)],
              const SizedBox(height: 20),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final f in const ['All', 'Open', 'Closed', 'Disabled'])
                  ChoiceChip(
                    label: Text(f),
                    selected: _f == f,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _f = f),
                  ),
              ]),
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search by name or code',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _q.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() {
                            _search.clear();
                            _q = '';
                          }),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              if (all.isEmpty)
                SizedBox(
                  height: 360,
                  child: EmptyView(
                    icon: Icons.add_business_rounded,
                    title: 'Onboard your first restaurant',
                    message:
                        'Create a restaurant, set its brand colors and owner account, and it is ready to take orders.',
                    action: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(220, 50),
                      ),
                      onPressed: () => _create(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New restaurant'),
                    ),
                  ),
                )
              else if (list.isEmpty)
                const SizedBox(
                  height: 240,
                  child: EmptyView(
                    icon: Icons.search_off_rounded,
                    title: 'No restaurant matches your search',
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 900
                        ? 3
                        : c.maxWidth >= 580
                        ? 2
                        : 1;
                    const gap = 16.0;
                    final w = (c.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final r in list)
                          SizedBox(
                            width: w,
                            child: _RestaurantCard(r: r, repo: _repo),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );

    if (wide) {
      final muted = t.colorScheme.onSurface.withValues(alpha: 0.55);
      return Scaffold(
        body: Row(
          children: [
            AdminSidebar(
              brandName: AppBrand.name,
              brandLogoUrl: '',
              brandColor: AppBrand.color,
              footerNote: 'Platform console',
              entries: entries,
              selected: _page,
              onSelect: (i) => setState(() => _page = i),
              userName: (user?.name.isNotEmpty ?? false)
                  ? user!.name
                  : (user?.email ?? ''),
              userRole: 'Platform owner',
              onSignOut: () => session.signOut(),
            ),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 68,
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Row(
                      children: [
                        Text(
                          'Platform',
                          style: t.textTheme.bodyMedium?.copyWith(
                            color: muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: muted,
                          ),
                        ),
                        Text(
                          pageNames[_page],
                          style: t.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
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
                      ],
                    ),
                  ),
                  Expanded(child: _page == 0 ? const PlatformOverview() : content),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(pageNames[_page]),
        actions: [
          IconButton(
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
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => session.signOut(),
          ),
        ],
      ),
      body: _page == 0 ? const PlatformOverview() : content,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (i) => setState(() => _page = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights_rounded), label: 'Overview'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront_rounded), label: 'Restaurants'),
        ],
      ),
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({required this.r, required this.repo});
  final Restaurant r;
  final RestaurantRepo repo;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.6);
    final dark = t.brightness == Brightness.dark;
    final statusColor = !r.isActive
        ? t.colorScheme.error
        : r.isOpen
            ? const Color(0xFF16A34A)
            : const Color(0xFFD97706);
    final statusText = !r.isActive ? 'Disabled' : (r.isOpen ? 'Open now' : 'Closed');

    Widget fact(IconData icon, String label, String value) => Expanded(
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: r.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, size: 17, color: r.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.labelSmall?.copyWith(color: muted)),
                Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
              ]),
            ),
          ]),
        );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: softCard(context, radius: 26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 150,
          child: Stack(fit: StackFit.expand, children: [
            DecoratedBox(decoration: BoxDecoration(gradient: Skin.gradient(r.primary))),
            if (r.bannerUrl.isNotEmpty) NetImage(r.bannerUrl),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withValues(alpha: 0.18), Colors.transparent, Colors.black.withValues(alpha: 0.28)],
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(20)),
                child: Text('#${r.code}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11.5, letterSpacing: 0.8)),
              ),
            ),
            Positioned(
              right: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: dark ? const Color(0xFF1A1D23) : Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.circle, size: 8, color: statusColor),
                  const SizedBox(width: 6),
                  Text(statusText, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: statusColor)),
                ]),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Transform.translate(
              offset: const Offset(0, -28),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: dark ? const Color(0xFF1A1D23) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 14, offset: const Offset(0, 5))],
                  ),
                  padding: const EdgeInsets.all(3),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: r.logoUrl.isEmpty
                        ? ColoredBox(color: r.primary.withValues(alpha: 0.14), child: Icon(Icons.storefront_rounded, color: r.primary))
                        : NetImage(r.logoUrl),
                  ),
                ),
              ]),
            ),
            Transform.translate(
              offset: const Offset(0, -16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                const SizedBox(height: 3),
                Text(r.tagline.isEmpty ? 'No tagline yet' : r.tagline, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.textTheme.bodyMedium?.copyWith(color: muted)),
              ]),
            ),
            Transform.translate(
              offset: const Offset(0, -6),
              child: Row(children: [
                fact(Icons.delivery_dining_rounded, 'Delivery', r.money(r.deliveryFee)),
                const SizedBox(width: 10),
                fact(Icons.shopping_basket_outlined, 'Min order', r.money(r.minOrder)),
              ]),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: GradientButton(
                  label: 'Manage',
                  icon: Icons.arrow_forward_rounded,
                  height: 46,
                  onPressed: () => context.read<TenantController>().enter(r.id),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                tooltip: 'Customer QR',
                style: IconButton.styleFrom(fixedSize: const Size(46, 46)),
                icon: const Icon(Icons.qr_code_2_rounded),
                onPressed: () => showDialog<void>(context: context, builder: (_) => _QrDialog(r: r)),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: r.isActive ? 'Disable restaurant' : 'Enable restaurant',
                child: Switch(
                  value: r.isActive,
                  onChanged: (v) async {
                    try {
                      await repo.setActive(r.id, v);
                    } catch (_) {
                      if (context.mounted) showToast(context, 'Could not update', error: true);
                    }
                  },
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _QrDialog extends StatelessWidget {
  const _QrDialog({required this.r});
  final Restaurant r;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(r.name),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: QrImageView(
            data: '${AppBrand.scheme}://r/${r.code}',
            size: 200,
            backgroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        SelectableText(
          r.code,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () {
          Clipboard.setData(ClipboardData(text: r.code));
          showToast(context, 'Code copied');
        },
        child: const Text('Copy code'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  );
}

class _CreateRestaurantDialog extends StatefulWidget {
  const _CreateRestaurantDialog();

  @override
  State<_CreateRestaurantDialog> createState() =>
      _CreateRestaurantDialogState();
}

class _CreateRestaurantDialogState extends State<_CreateRestaurantDialog> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _ownerName = TextEditingController();
  final _ownerEmail = TextEditingController();
  final _ownerPass = TextEditingController();
  int _primary = 0xFFE4572E;
  bool _busy = false;
  bool _codeEdited = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(() {
      if (!_codeEdited) {
        final base = _name.text
            .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
            .toUpperCase();
        _code.text = base.length > 6 ? base.substring(0, 6) : base;
      }
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _code, _ownerName, _ownerEmail, _ownerPass]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    final repo = RestaurantRepo();
    final code = _code.text.trim().toUpperCase();
    setState(() => _busy = true);
    FirebaseApp? temp;
    try {
      if (await repo.codeTaken(code)) {
        throw 'The code "$code" is already used. Choose another.';
      }
      // Create the owner login on a throw-away app so this session stays signed in.
      temp = await Firebase.initializeApp(
        name: 'owner-${DateTime.now().millisecondsSinceEpoch}',
        options: Firebase.app().options,
      );
      final auth = FirebaseAuth.instanceFor(app: temp);
      final cred = await auth.createUserWithEmailAndPassword(
        email: _ownerEmail.text.trim(),
        password: _ownerPass.text,
      );
      final ownerUid = cred.user!.uid;
      await auth.signOut();

      final id = await repo.create(
        Restaurant(
          id: '',
          name: _name.text.trim(),
          code: code,
          primaryColor: _primary,
        ),
        ownerUid,
      );
      await repo.assignOwner(
        ownerUid,
        id,
        _ownerName.text.trim(),
        _ownerEmail.text.trim(),
      );
      if (mounted) {
        Navigator.pop(context);
        showToast(
          context,
          '${_name.text.trim()} created. Owner can now sign in.',
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        showToast(
          context,
          e.code == 'email-already-in-use'
              ? 'That owner email is already registered'
              : (e.message ?? e.code),
          error: true,
        );
      }
    } catch (e) {
      if (mounted)
        showToast(
          context,
          e is String ? e : 'Could not create the restaurant',
          error: true,
        );
    } finally {
      await temp?.delete();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New restaurant'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Field(
                  controller: _name,
                  label: 'Restaurant name',
                  icon: Icons.storefront_outlined,
                  validator: (v) => requiredField(v, 'Name'),
                ),
                TextFormField(
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) => _codeEdited = true,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'At least 3 letters or digits'
                      : null,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Customer code',
                    helperText: 'Customers type or scan this to join',
                    prefixIcon: Icon(Icons.tag_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                BrandColorPicker(
                  label: 'Brand color',
                  value: _primary,
                  onChanged: (v) => setState(() => _primary = v),
                ),
                const SizedBox(height: 20),
                Text(
                  'Owner account',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Field(
                  controller: _ownerName,
                  label: 'Owner name',
                  icon: Icons.person_outline,
                  validator: (v) => requiredField(v, 'Owner name'),
                ),
                Field(
                  controller: _ownerEmail,
                  label: 'Owner email',
                  icon: Icons.mail_outline,
                  keyboard: TextInputType.emailAddress,
                  validator: validEmail,
                ),
                Field(
                  controller: _ownerPass,
                  label: 'Temporary password',
                  icon: Icons.lock_outline,
                  validator: validPassword,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }
}
