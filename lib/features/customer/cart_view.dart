import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/cart_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../data/models/promo.dart';
import '../../core/widgets/common.dart';
import 'checkout_view.dart';

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My cart'),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () async {
                if (await confirm(context, 'Clear cart?', 'Remove all items from your cart.', action: 'Clear')) {
                  cart.clear();
                }
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: cart.isEmpty
          ? const EmptyView(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Add something delicious from the menu.')
          : MaxWidth(
              width: 720,
              child: Column(children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: cart.lines.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      if (i == cart.lines.length) return _Summary(r: r, subtotal: cart.subtotal, promo: cart.promo);
                      final l = cart.lines[i];
                      return Dismissible(
                        key: ValueKey(l.itemId),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => cart.setQty(l.itemId, 0),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                              color: t.colorScheme.error, borderRadius: BorderRadius.circular(18)),
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                        ),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(children: [
                              SizedBox(width: 72, height: 72, child: NetImage(l.imageUrl, radius: 14)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(l.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(r.money(l.total),
                                      style: t.textTheme.titleSmall?.copyWith(
                                          color: t.colorScheme.primary, fontWeight: FontWeight.w800)),
                                ]),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                    color: t.colorScheme.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Row(children: [
                                  IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => cart.setQty(l.itemId, l.qty - 1),
                                      icon: Icon(l.qty == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
                                          size: 20)),
                                  Text('${l.qty}', style: const TextStyle(fontWeight: FontWeight.w800)),
                                  IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => cart.setQty(l.itemId, l.qty + 1),
                                      icon: const Icon(Icons.add_rounded, size: 20)),
                                ]),
                              ),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: FilledButton(
                      onPressed: () {
                        if (r.minOrder > 0 && cart.subtotal < r.minOrder) {
                          showToast(context, 'Minimum order is ${r.money(r.minOrder)}', error: true);
                          return;
                        }
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutView()));
                      },
                      child: Text('Checkout  •  ${r.money(r.pricing(cart.subtotal, promo: cart.promo).total)}'),
                    ),
                  ),
                ),
              ]),
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.r, required this.subtotal, this.promo});
  final Restaurant r;
  final double subtotal;
  final Promo? promo;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BillRows(r: r, p: r.pricing(subtotal, promo: promo)),
        ),
      );
}

/// Price breakdown shared by cart, checkout and order details.
class BillRows extends StatelessWidget {
  const BillRows({super.key, required this.r, required this.p});
  final Restaurant r;
  final Pricing p;

  Widget _row(BuildContext context, String l, String v, {bool bold = false, Color? color}) {
    final t = Theme.of(context);
    final style = (bold ? t.textTheme.titleMedium : t.textTheme.bodyMedium)
        ?.copyWith(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [Expanded(child: Text(l, style: style)), Text(v, style: style)]),
    );
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        _row(context, 'Subtotal', r.money(p.subtotal)),
        if (p.discount > 0)
          _row(context, 'Discount (${r.discountPercent.toStringAsFixed(0)}%)', '- ${r.money(p.discount)}',
              color: Colors.green),
        if (p.promoDiscount > 0)
          _row(context, 'Promo ${p.promoCode}', '- ${r.money(p.promoDiscount)}', color: Colors.green),
        if (p.tax > 0) _row(context, 'Tax (${r.taxPercent.toStringAsFixed(0)}%)', r.money(p.tax)),
        _row(context, 'Delivery', p.delivery == 0 ? 'Free' : r.money(p.delivery),
            color: p.delivery == 0 ? Colors.green : null),
        const Divider(height: 20),
        _row(context, 'Total', r.money(p.total), bold: true),
      ]);
}
