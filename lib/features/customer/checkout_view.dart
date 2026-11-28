import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/cart_controller.dart';
import 'promo_box.dart';
import '../../core/state/catalog_controller.dart';
import '../../core/state/session_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/repos/order_repo.dart';
import 'cart_view.dart';
import 'order_tracking_view.dart';

class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<SessionController>().user;
    _name = TextEditingController(text: u?.name ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _address = TextEditingController(text: u?.address ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    if (!_form.currentState!.validate()) return;
    final cart = context.read<CartController>();
    final session = context.read<SessionController>();
    final r = context.read<TenantController>().restaurant!;
    final catalog = context.read<CatalogController>();

    if (!r.isOpen) {
      showToast(context, '${r.name} is closed right now', error: true);
      return;
    }
    // Make sure prices and availability are current before charging.
    final removed = cart.reconcile(catalog.allItems);
    if (removed.isNotEmpty) {
      showToast(context, 'Removed unavailable: ${removed.join(', ')}', error: true);
      if (cart.isEmpty) Navigator.pop(context);
      return;
    }
    final p = r.pricing(cart.subtotal, promo: cart.promo);
    if (r.minOrder > 0 && cart.subtotal < r.minOrder) {
      showToast(context, 'Minimum order is ${r.money(r.minOrder)}', error: true);
      return;
    }

    setState(() => _busy = true);
    try {
      final order = AppOrder(
        id: '',
        userId: session.uid ?? '',
        userName: _name.text.trim(),
        userPhone: _phone.text.trim(),
        address: _address.text.trim(),
        lines: cart.lines,
        subtotal: p.subtotal,
        discount: p.discount,
        tax: p.tax,
        deliveryFee: p.delivery,
        total: p.total,
        status: OrderStatus.placed,
        createdAt: DateTime.now(),
        note: _note.text.trim(),
        promoCode: p.promoCode,
        promoDiscount: p.promoDiscount,
      );
      final id = await OrderRepo().place(order);
      // Remember contact details for next time.
      session.updateProfile(
          name: _name.text.trim(), phone: _phone.text.trim(), address: _address.text.trim());
      cart.clear();
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingView(orderId: id)));
    } catch (e) {
      if (mounted) {
        final promoRejected = p.promoCode.isNotEmpty && e is FirebaseException && e.code == 'permission-denied';
        if (promoRejected) {
          cart.applyPromo(null);
          showToast(context, 'Promo code ${p.promoCode} is no longer valid. It was removed - please try again.', error: true);
        } else {
          showToast(context, 'Could not place order. Check your connection and try again.', error: true);
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: MaxWidth(
        width: 720,
        child: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            const SectionTitle('Delivery details'),
            Field(controller: _name, label: 'Full name', icon: Icons.person_outline,
                validator: (v) => requiredField(v, 'Name')),
            Field(controller: _phone, label: 'Phone number', icon: Icons.phone_outlined,
                keyboard: TextInputType.phone,
                validator: (v) => (v == null || v.trim().length < 7) ? 'Enter a valid phone number' : null),
            Field(controller: _address, label: 'Delivery address', icon: Icons.location_on_outlined,
                maxLines: 2, validator: (v) => requiredField(v, 'Address')),
            Field(controller: _note, label: 'Note (optional)',
                icon: Icons.edit_note_rounded, maxLines: 2),
            const SectionTitle('Payment'),
            Card(
              child: ListTile(
                leading: Icon(Icons.payments_outlined, color: t.colorScheme.primary),
                title: const Text('Cash on delivery', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Pay the rider when your food arrives'),
                trailing: Icon(Icons.check_circle_rounded, color: t.colorScheme.primary),
              ),
            ),
            const SectionTitle('Promo code'),
            const PromoBox(),
            const SectionTitle('Order summary'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  for (final l in cart.lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(children: [
                        Text('${l.qty}×', style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(l.name)),
                        Text(r.money(l.total)),
                      ]),
                    ),
                  const Divider(height: 24),
                  BillRows(r: r, p: r.pricing(cart.subtotal, promo: cart.promo)),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            BusyButton(
              label: 'Place order  •  ${r.money(r.pricing(cart.subtotal, promo: cart.promo).total)}',
              busy: _busy,
              onPressed: _place,
            ),
            const SizedBox(height: 16),
          ]),
        ),
      ),
    );
  }
}
