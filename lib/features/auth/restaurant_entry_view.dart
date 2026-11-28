import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../core/brand/app_brand.dart';
import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import 'login_view.dart';

/// First screen for customers: pick a restaurant from the directory (search by
/// name, address or code), scan its QR, or type its code.
class RestaurantEntryView extends StatefulWidget {
  const RestaurantEntryView({super.key});

  @override
  State<RestaurantEntryView> createState() => _RestaurantEntryViewState();
}

class _RestaurantEntryViewState extends State<RestaurantEntryView> {
  final _search = TextEditingController();
  List<Restaurant> _all = [];
  bool _loading = true;
  bool _failed = false;
  bool _busy = false;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final list = await context.read<TenantController>().directory();
      if (!mounted) return;
      setState(() => _all = list);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
    if (mounted) setState(() => _loading = false);
  }

  List<Restaurant> get _filtered {
    final q = _q.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all
        .where((r) =>
            r.name.toLowerCase().contains(q) ||
            r.address.toLowerCase().contains(q) ||
            r.tagline.toLowerCase().contains(q) ||
            r.code.toLowerCase() == q)
        .toList();
  }

  Future<void> _join(String raw) async {
    if (_busy) return;
    setState(() => _busy = true);
    final err = await context.read<TenantController>().joinByCode(raw);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) showToast(context, err, error: true);
  }

  Future<void> _open(Restaurant r) async {
    if (_busy) return;
    setState(() => _busy = true);
    await context.read<TenantController>().joinRestaurant(r);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _scan() async {
    final raw = await Navigator.push<String>(
        context, MaterialPageRoute(builder: (_) => const _ScanView()));
    if (raw != null && mounted) await _join(raw);
  }

  Future<void> _enterCode() async {
    final c = TextEditingController();
    final raw = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Enter restaurant code',
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          TextField(
            controller: c,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.go,
            onSubmitted: (v) => Navigator.pop(ctx, v),
            decoration: const InputDecoration(
              labelText: 'Restaurant code',
              hintText: 'e.g. KFC101',
              prefixIcon: Icon(Icons.pin_outlined),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Continue')),
        ]),
      ),
    );
    c.dispose();
    if (raw != null && raw.trim().isNotEmpty && mounted) await _join(raw);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final signedIn = context.watch<SessionController>().signedIn;
    final items = _filtered;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: MaxWidth(
            width: 560,
            child: RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    sliver: SliverList.list(children: [
                      Row(children: [
                        AppBrand.logo(size: 48),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Find a restaurant',
                                style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                            Text(AppBrand.tagline,
                                style: t.textTheme.bodySmall?.copyWith(
                                    color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _search,
                        onChanged: (v) => setState(() => _q = v),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search by name or area',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _q.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () => setState(() {
                                    _search.clear();
                                    _q = '';
                                  })),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _busy ? null : _scan,
                            icon: const Icon(Icons.qr_code_scanner_rounded),
                            label: const Text('Scan QR'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _busy ? null : _enterCode,
                            icon: const Icon(Icons.pin_outlined),
                            label: const Text('Enter code'),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 20),
                      if (!_loading && !_failed && items.isNotEmpty)
                        Text(_q.isEmpty ? 'Restaurants' : '${items.length} found',
                            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                  if (_loading)
                    const SliverFillRemaining(hasScrollBody: false, child: Loading())
                  else if (_failed)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyView(
                        icon: Icons.wifi_off_rounded,
                        title: 'Could not load restaurants',
                        message: 'Check your connection, or use a QR code or restaurant code.',
                        action: FilledButton(onPressed: _load, child: const Text('Try again')),
                      ),
                    )
                  else if (items.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyView(
                        icon: Icons.search_off_rounded,
                        title: _q.isEmpty ? 'No restaurants yet' : 'No match for "$_q"',
                        message: 'You can also scan a QR code or enter a restaurant code.',
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      sliver: SliverList.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _RestaurantTile(r: items[i], onTap: () => _open(items[i])),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: signedIn
                            ? TextButton(
                                onPressed: () => context.read<SessionController>().signOut(),
                                child: const Text('Sign out'))
                            : TextButton(
                                onPressed: () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => const LoginView(staffOnly: true))),
                                child: const Text('Restaurant staff? Sign in')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestaurantTile extends StatelessWidget {
  const _RestaurantTile({required this.r, required this.onTap});
  final Restaurant r;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.6);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            SizedBox(
              width: 60,
              height: 60,
              child: r.logoUrl.isNotEmpty
                  ? NetImage(r.logoUrl, radius: 14)
                  : Container(
                      decoration: BoxDecoration(
                          color: r.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.storefront_rounded, color: r.primary),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                if (r.tagline.isNotEmpty)
                  Text(r.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.bodySmall?.copyWith(color: muted)),
                if (r.address.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(children: [
                      Icon(Icons.place_outlined, size: 14, color: muted),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(r.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.textTheme.bodySmall?.copyWith(color: muted)),
                      ),
                    ]),
                  ),
              ]),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: (r.isOpen ? Colors.green : Colors.grey).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(r.isOpen ? 'Open' : 'Closed',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: r.isOpen ? Colors.green.shade700 : Colors.grey.shade600)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ScanView extends StatefulWidget {
  const _ScanView();

  @override
  State<_ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<_ScanView> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Scan restaurant QR'),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(children: [
        MobileScanner(
          controller: _controller,
          onDetect: (capture) {
            if (_done) return;
            final v = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
            if (v != null && v.isNotEmpty) {
              _done = true;
              Navigator.pop(context, v);
            }
          },
          errorBuilder: (context, error, _) => const EmptyView(
            icon: Icons.no_photography_outlined,
            title: 'Camera unavailable',
            message: 'Allow camera access in settings, or type the restaurant code instead.',
          ),
        ),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
      ]),
    );
  }
}
