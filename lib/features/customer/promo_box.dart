import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/state/cart_controller.dart';
import '../../core/state/tenant_controller.dart';
import '../../data/repos/promo_repo.dart';

/// "Have a promo code?" box shown at checkout.
class PromoBox extends StatefulWidget {
  const PromoBox({super.key});

  @override
  State<PromoBox> createState() => _PromoBoxState();
}

class _PromoBoxState extends State<PromoBox> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final cart = context.read<CartController>();
    final r = context.read<TenantController>().restaurant!;
    final code = PromoRepo.normalize(_code.text);
    if (code.isEmpty) {
      setState(() => _error = 'Enter a promo code');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final promo = await PromoRepo().find(code);
      if (!mounted) return;
      if (promo == null) {
        setState(() => _error = 'That code does not exist');
      } else {
        final problem = promo.problem(cart.subtotal, r.money);
        if (problem != null) {
          setState(() => _error = problem);
        } else {
          cart.applyPromo(promo);
          _code.clear();
        }
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not check the code. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cart = context.watch<CartController>();
    final r = context.watch<TenantController>().restaurant!;
    final promo = cart.promo;
    final pc = t.colorScheme.primary;

    if (promo != null) {
      final problem = promo.problem(cart.subtotal, r.money);
      final saving = r.pricing(cart.subtotal, promo: promo).promoDiscount;
      final ok = problem == null;
      final color = ok ? const Color(0xFF16A34A) : t.colorScheme.error;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(13)),
              child: Icon(ok ? Icons.local_offer_rounded : Icons.error_outline_rounded, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(promo.code, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                Text(
                  ok ? 'You save ${r.money(saving)}' : problem,
                  style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ]),
            ),
            TextButton(onPressed: () => cart.applyPromo(null), child: const Text('Remove')),
          ]),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: TextField(
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _apply(),
            decoration: InputDecoration(
              hintText: 'Promo code',
              prefixIcon: Icon(Icons.local_offer_outlined, color: pc),
              errorText: _error,
              errorMaxLines: 2,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 54,
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 54)),
            onPressed: _busy ? null : _apply,
            child: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2))
                : const Text('Apply'),
          ),
        ),
      ]),
      const SizedBox(height: 4),
    ]);
  }
}
