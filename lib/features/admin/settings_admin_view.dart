import '../../core/brand/app_brand.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/repos/misc_repos.dart';
import 'admin_ui.dart';
import 'admin_widgets.dart';

/// Branding, pricing rules and the customer QR code of the restaurant.
class SettingsAdminView extends StatefulWidget {
  const SettingsAdminView({super.key});

  @override
  State<SettingsAdminView> createState() => _SettingsAdminViewState();
}

class _SettingsAdminViewState extends State<SettingsAdminView> {
  final _key = GlobalKey<FormState>();
  late Restaurant _r;
  late final TextEditingController _name, _tagline, _phone, _address, _currency;
  late final TextEditingController _delivery, _free, _discount, _tax, _min;
  late String _logo, _banner;
  late int _primary, _secondary;
  bool _busy = false;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    _r = context.read<TenantController>().restaurant!;
    String n(double v) => v == 0
        ? ''
        : (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString());
    _name = TextEditingController(text: _r.name);
    _tagline = TextEditingController(text: _r.tagline);
    _phone = TextEditingController(text: _r.phone);
    _address = TextEditingController(text: _r.address);
    _currency = TextEditingController(text: _r.currency);
    _delivery = TextEditingController(text: n(_r.deliveryFee));
    _free = TextEditingController(text: n(_r.freeDeliveryAbove));
    _discount = TextEditingController(text: n(_r.discountPercent));
    _tax = TextEditingController(text: n(_r.taxPercent));
    _min = TextEditingController(text: n(_r.minOrder));
    _logo = _r.logoUrl;
    _banner = _r.bannerUrl;
    _primary = _r.primaryColor;
    _secondary = _r.secondaryColor;
    for (final c in [
      _name,
      _tagline,
      _currency,
      _delivery,
      _free,
      _discount,
      _tax,
      _min,
    ]) {
      c.addListener(() {
        if (mounted) setState(() {});
      });
    }
  }

  /// The restaurant as it would be if the form were saved right now.
  Restaurant get _draft => _r.copyWith(
    name: _name.text.trim().isEmpty ? _r.name : _name.text.trim(),
    currency: _currency.text.trim().isEmpty ? 'Rs' : _currency.text.trim(),
    deliveryFee: _n(_delivery),
    freeDeliveryAbove: _n(_free),
    discountPercent: _n(_discount).clamp(0, 100).toDouble(),
    taxPercent: _n(_tax).clamp(0, 100).toDouble(),
    minOrder: _n(_min),
  );

  @override
  void dispose() {
    for (final c in [
      _name,
      _tagline,
      _phone,
      _address,
      _currency,
      _delivery,
      _free,
      _discount,
      _tax,
      _min,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _n(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await RestaurantRepo().updateSettings(_r.id, {
        'name': _name.text.trim(),
        'tagline': _tagline.text.trim(),
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
        'currency': _currency.text.trim().isEmpty
            ? 'Rs'
            : _currency.text.trim(),
        'logoUrl': _logo,
        'bannerUrl': _banner,
        'primaryColor': _primary,
        'secondaryColor': _secondary,
        'deliveryFee': _n(_delivery),
        'freeDeliveryAbove': _n(_free),
        'discountPercent': _n(_discount).clamp(0, 100),
        'taxPercent': _n(_tax).clamp(0, 100),
        'minOrder': _n(_min),
      });
      if (mounted) showToast(context, 'Settings saved');
    } catch (_) {
      if (mounted) showToast(context, 'Could not save settings', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _amount(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.trim());
    return (n == null || n < 0) ? 'Enter a valid number' : null;
  }

  @override
  Widget build(BuildContext context) {
    final live = context.watch<TenantController>().restaurant;
    final t = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final qrData = '${AppBrand.scheme}://r/${_r.code}';

    final branding = AdminCard(
      title: 'Branding',
      subtitle: 'Customers see these across the whole app.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              ImagePickerField(
                label: 'Logo',
                url: _logo,
                onChanged: (u) => setState(() => _logo = u),
              ),
              ImagePickerField(
                label: 'Home banner (optional)',
                url: _banner,
                aspect: 2,
                onChanged: (u) => setState(() => _banner = u),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Field(
            controller: _name,
            label: 'Restaurant name',
            icon: Icons.storefront_outlined,
            validator: (v) => requiredField(v, 'Name'),
          ),
          Field(
            controller: _tagline,
            label: 'Tagline',
            icon: Icons.short_text_rounded,
          ),
          BrandColorPicker(
            label: 'Primary color',
            value: _primary,
            onChanged: (v) => setState(() => _primary = v),
          ),
          const SizedBox(height: 18),
          BrandColorPicker(
            label: 'Accent color',
            value: _secondary,
            onChanged: (v) => setState(() => _secondary = v),
          ),
        ],
      ),
    );

    final business = AdminCard(
      title: 'Pricing & delivery',
      subtitle: 'Applied to every order at checkout.',
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Field(
                  controller: _currency,
                  label: 'Currency',
                  icon: Icons.attach_money_rounded,
                  validator: (v) => requiredField(v, 'Currency'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Field(
                  controller: _delivery,
                  label: 'Delivery fee',
                  icon: Icons.delivery_dining_outlined,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _amount,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Field(
                  controller: _free,
                  label: 'Free delivery above',
                  hint: '0 = off',
                  icon: Icons.local_shipping_outlined,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _amount,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Field(
                  controller: _min,
                  label: 'Minimum order',
                  hint: '0 = none',
                  icon: Icons.shopping_basket_outlined,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _amount,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Field(
                  controller: _discount,
                  label: 'Discount %',
                  icon: Icons.percent_rounded,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _amount,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Field(
                  controller: _tax,
                  label: 'Tax %',
                  icon: Icons.receipt_outlined,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _amount,
                ),
              ),
            ],
          ),
          Field(
            controller: _phone,
            label: 'Contact phone',
            icon: Icons.phone_outlined,
            keyboard: TextInputType.phone,
          ),
          Field(
            controller: _address,
            label: 'Address',
            icon: Icons.location_on_outlined,
            maxLines: 2,
          ),
        ],
      ),
    );

    final qr = AdminCard(
      title: 'Customer access',
      subtitle: 'Customers join your restaurant with this code or QR.',
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: QrImageView(
              data: qrData,
              size: 180,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text('Restaurant code', style: t.textTheme.bodySmall),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _r.code,
                style: t.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              IconButton(
                tooltip: 'Copy code',
                icon: const Icon(Icons.copy_rounded, size: 20),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _r.code));
                  showToast(context, 'Code copied');
                },
              ),
            ],
          ),
          Text(
            'Print the QR on menus, receipts and tables.',
            textAlign: TextAlign.center,
            style: t.textTheme.bodySmall,
          ),
        ],
      ),
    );

    final preview = _CheckoutPreview(draft: _draft);

    return MaxWidth(
      width: 1240,
      child: Form(
        key: _key,
        child: ListView(
          padding: EdgeInsets.all(wide ? 28 : 16),
          children: [
            PageHeader(
              title: 'Settings',
              subtitle:
                  'Branding, pricing and delivery rules. Saved changes apply to every new order instantly.',
              actions: [
                SizedBox(
                  width: 170,
                  child: BusyButton(
                    label: 'Save changes',
                    icon: Icons.check_rounded,
                    busy: _busy,
                    onPressed: live == null ? null : _save,
                  ),
                ),
              ],
            ),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        branding,
                        const SizedBox(height: 16),
                        business,
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [preview, const SizedBox(height: 16), qr],
                    ),
                  ),
                ],
              )
            else ...[
              branding,
              const SizedBox(height: 14),
              business,
              const SizedBox(height: 14),
              preview,
              const SizedBox(height: 14),
              qr,
            ],
            const SizedBox(height: 20),
            BusyButton(
              label: 'Save changes',
              busy: _busy,
              onPressed: live == null ? null : _save,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Shows exactly how the entered rules will price a customer's order.
class _CheckoutPreview extends StatefulWidget {
  const _CheckoutPreview({required this.draft});
  final Restaurant draft;

  @override
  State<_CheckoutPreview> createState() => _CheckoutPreviewState();
}

class _CheckoutPreviewState extends State<_CheckoutPreview> {
  double _subtotal = 1500;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final r = widget.draft;
    final p = r.pricing(_subtotal);
    final belowMin = r.minOrder > 0 && _subtotal < r.minOrder;
    Widget row(String l, String v, {bool bold = false, Color? color}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l,
                  style: TextStyle(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                    fontSize: bold ? 16 : 14,
                    color: color,
                  ),
                ),
              ),
              Text(
                v,
                style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  fontSize: bold ? 18 : 14,
                  color: color,
                ),
              ),
            ],
          ),
        );

    return AdminCard(
      title: 'Live checkout preview',
      subtitle:
          'Drag the slider to see what a customer pays with your current rules.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Cart value', style: t.textTheme.bodySmall),
              const Spacer(),
              Text(
                r.money(_subtotal),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          Slider(
            value: _subtotal,
            min: 200,
            max: 6000,
            divisions: 58,
            onChanged: (v) => setState(() => _subtotal = v),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                row('Subtotal', r.money(p.subtotal)),
                if (p.discount > 0)
                  row(
                    'Discount (${r.discountPercent.toStringAsFixed(0)}%)',
                    '- ${r.money(p.discount)}',
                    color: Colors.green.shade600,
                  ),
                if (p.tax > 0)
                  row(
                    'Tax (${r.taxPercent.toStringAsFixed(0)}%)',
                    r.money(p.tax),
                  ),
                row(
                  'Delivery',
                  p.delivery == 0 ? 'Free' : r.money(p.delivery),
                  color: p.delivery == 0 ? Colors.green.shade600 : null,
                ),
                const Divider(height: 18),
                row('Customer pays', r.money(p.total), bold: true),
              ],
            ),
          ),
          if (belowMin)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: t.colorScheme.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Below the minimum order of ${r.money(r.minOrder)} - checkout is blocked.',
                      style: TextStyle(
                        color: t.colorScheme.error,
                        fontSize: 12.5,
                      ),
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
