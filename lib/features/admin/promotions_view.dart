import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/state/tenant_controller.dart';
import '../../core/tenant/restaurant.dart';
import '../../core/widgets/common.dart';
import '../../data/models/order.dart';
import '../../data/models/promo.dart';
import '../../data/repos/promo_repo.dart';
import 'admin_ui.dart';
import 'web_skin.dart';

/// Promo codes: create, pause, and see what each code is worth.
class PromotionsView extends StatefulWidget {
  const PromotionsView({super.key, required this.orders});
  final List<AppOrder> orders;

  @override
  State<PromotionsView> createState() => _PromotionsViewState();
}

class _PromotionsViewState extends State<PromotionsView> {
  final _repo = PromoRepo();
  late final Stream<List<Promo>> _stream = _repo.watchAll();

  Future<void> _edit([Promo? p]) async {
    final r = context.read<TenantController>().restaurant!;
    final result = await showDialog<Promo>(
      context: context,
      builder: (_) => _PromoDialog(initial: p, currency: r.currency, repo: _repo),
    );
    if (result == null || !mounted) return;
    try {
      await _repo.save(result, isNew: p == null);
      if (mounted) showToast(context, p == null ? 'Promo ${result.code} created' : 'Promo ${result.code} updated');
    } catch (_) {
      if (mounted) showToast(context, 'Could not save the promo code', error: true);
    }
  }

  Future<void> _delete(Promo p) async {
    final ok = await confirm(context, 'Delete ${p.code}?', 'Customers will no longer be able to use this code. Past orders keep their discount.', action: 'Delete', danger: true);
    if (!ok) return;
    try {
      await _repo.delete(p.code);
    } catch (_) {
      if (mounted) showToast(context, 'Could not delete the code', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.watch<TenantController>().restaurant!;
    final t = Theme.of(context);
    final pc = t.colorScheme.primary;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;

    return StreamBuilder<List<Promo>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) return ErrorView(snap.error);
        if (!snap.hasData) return const Loading();
        final promos = snap.data!;
        final live = promos.where((p) => p.isLive).length;
        final redemptions = promos.fold<int>(0, (s, p) => s + p.usedCount);
        final given = widget.orders.where((o) => o.status != OrderStatus.cancelled).fold<double>(0, (s, o) => s + o.promoDiscount);
        final best = promos.isEmpty ? null : (promos.toList()..sort((a, b) => b.usedCount.compareTo(a.usedCount))).first;

        final kpis = [
          KpiCard(icon: Icons.local_offer_rounded, label: 'Live codes', value: '$live', color: pc, hint: '${promos.length} in total', watermark: Icons.local_offer_rounded),
          KpiCard(icon: Icons.redeem_rounded, label: 'Redemptions', value: '$redemptions', color: const Color(0xFF3B82F6), hint: 'Times codes were used', watermark: Icons.redeem_rounded),
          KpiCard(icon: Icons.savings_rounded, label: 'Discount given', value: r.money(given), color: const Color(0xFF16A34A), hint: 'Across recent orders', watermark: Icons.savings_rounded),
          KpiCard(
            icon: Icons.emoji_events_rounded,
            label: 'Top code',
            value: best == null || best.usedCount == 0 ? '-' : best.code,
            color: const Color(0xFFF59E0B),
            hint: best == null || best.usedCount == 0 ? 'No redemptions yet' : '${best.usedCount} redemptions',
            watermark: Icons.emoji_events_rounded,
          ),
        ];
        final cols = wide ? 4 : (width >= 600 ? 2 : 1);

        return MaxWidth(
          width: 1240,
          child: ListView(
            padding: EdgeInsets.all(wide ? 28 : 16),
            children: [
              PageHeader(
                title: 'Promotions',
                subtitle: 'Create discount codes that bring customers back. Codes apply at checkout.',
                actions: [GradientButton(label: 'New promo code', icon: Icons.add_rounded, expand: false, height: 48, onPressed: _edit)],
              ),
              LayoutBuilder(builder: (context, c) {
                const gap = 16.0;
                final w = (c.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(spacing: gap, runSpacing: gap, children: [for (final k in kpis) SizedBox(width: w, child: k)]);
              }),
              const SizedBox(height: 20),
              if (promos.isEmpty)
                SizedBox(
                  height: 340,
                  child: EmptyView(
                    icon: Icons.local_offer_outlined,
                    title: 'No promo codes yet',
                    message: 'Try a welcome offer such as WELCOME10 for 10% off a first order.',
                    action: GradientButton(label: 'Create your first code', icon: Icons.add_rounded, expand: false, height: 48, onPressed: _edit),
                  ),
                )
              else
                LayoutBuilder(builder: (context, c) {
                  final colsList = c.maxWidth >= 860 ? 2 : 1;
                  const gap = 16.0;
                  final w = (c.maxWidth - gap * (colsList - 1)) / colsList;
                  return Wrap(spacing: gap, runSpacing: gap, children: [
                    for (final p in promos)
                      SizedBox(
                        width: w,
                        child: _PromoCard(
                          promo: p,
                          r: r,
                          onEdit: () => _edit(p),
                          onDelete: () => _delete(p),
                          onToggle: (v) async {
                            try {
                              await _repo.setActive(p.code, v);
                            } catch (_) {
                              if (context.mounted) showToast(context, 'Could not update the code', error: true);
                            }
                          },
                        ),
                      ),
                  ]);
                }),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo, required this.r, required this.onEdit, required this.onDelete, required this.onToggle});
  final Promo promo;
  final Restaurant r;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final pc = t.colorScheme.primary;
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.62);
    final status = !promo.isActive
        ? ('Paused', const Color(0xFF6B7280))
        : promo.isExpired
            ? ('Expired', t.colorScheme.error)
            : promo.isUsedUp
                ? ('Fully redeemed', const Color(0xFFD97706))
                : ('Live', const Color(0xFF16A34A));
    final used = promo.usageLimit > 0 ? promo.usedCount / promo.usageLimit : null;

    return Container(
      decoration: softCard(context, radius: 24),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: Skin.gradient(pc),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: pc.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.local_offer_rounded, size: 16, color: t.colorScheme.onPrimary),
              const SizedBox(width: 8),
              Text(promo.code, style: TextStyle(color: t.colorScheme.onPrimary, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 15)),
            ]),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(color: status.$2.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
            child: Text(status.$1, style: TextStyle(color: status.$2, fontWeight: FontWeight.w800, fontSize: 12)),
          ),
        ]),
        const SizedBox(height: 14),
        Text(promo.describe(r.money), style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        if (promo.description.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(promo.description, style: TextStyle(color: muted))),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: Text(
              promo.usageLimit > 0 ? '${promo.usedCount} of ${promo.usageLimit} redeemed' : '${promo.usedCount} redeemed',
              style: t.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Text(promo.expiresAt == null ? 'No expiry' : (promo.isExpired ? 'Expired ' : 'Ends ') + DateFormat('d MMM yyyy').format(promo.expiresAt!),
              style: t.textTheme.labelMedium?.copyWith(color: muted)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: used?.clamp(0.0, 1.0) ?? (promo.usedCount > 0 ? 1.0 : 0.0), minHeight: 7, backgroundColor: pc.withValues(alpha: 0.12), color: used == null ? pc.withValues(alpha: 0.5) : pc),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Switch(value: promo.isActive, onChanged: onToggle),
          Text(promo.isActive ? 'Active' : 'Paused', style: TextStyle(color: muted, fontWeight: FontWeight.w600)),
          const Spacer(),
          IconButton(
            tooltip: 'Copy code',
            icon: const Icon(Icons.copy_rounded, size: 20),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: promo.code));
              showToast(context, '${promo.code} copied');
            },
          ),
          IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined, size: 20), onPressed: onEdit),
          IconButton(tooltip: 'Delete', icon: Icon(Icons.delete_outline_rounded, size: 20, color: t.colorScheme.error), onPressed: onDelete),
        ]),
      ]),
    );
  }
}

class _PromoDialog extends StatefulWidget {
  const _PromoDialog({this.initial, required this.currency, required this.repo});
  final Promo? initial;
  final String currency;
  final PromoRepo repo;

  @override
  State<_PromoDialog> createState() => _PromoDialogState();
}

class _PromoDialogState extends State<_PromoDialog> {
  final _form = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.initial?.code ?? '');
  late final _desc = TextEditingController(text: widget.initial?.description ?? '');
  late final _value = TextEditingController(text: widget.initial == null ? '10' : _num(widget.initial!.value));
  late final _min = TextEditingController(text: widget.initial == null || widget.initial!.minOrder == 0 ? '' : _num(widget.initial!.minOrder));
  late final _max = TextEditingController(text: widget.initial == null || widget.initial!.maxDiscount == 0 ? '' : _num(widget.initial!.maxDiscount));
  late final _limit = TextEditingController(text: widget.initial == null || widget.initial!.usageLimit == 0 ? '' : '${widget.initial!.usageLimit}');
  late bool _percent = widget.initial?.isPercent ?? true;
  late bool _active = widget.initial?.isActive ?? true;
  late DateTime? _expires = widget.initial?.expiresAt;
  bool _busy = false;

  bool get _isNew => widget.initial == null;

  static String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    for (final c in [_code, _desc, _value, _min, _max, _limit]) {
      c.dispose();
    }
    super.dispose();
  }

  void _suggest() {
    const words = ['WELCOME', 'FEAST', 'SAVE', 'TREAT', 'YUM', 'BITE', 'DEAL'];
    final rnd = Random();
    _code.text = '${words[rnd.nextInt(words.length)]}${(_percent ? double.tryParse(_value.text) ?? 10 : 5).round()}';
  }

  double _parse(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final code = PromoRepo.normalize(_code.text);
    if (_isNew && await widget.repo.exists(code)) {
      if (mounted) {
        setState(() => _busy = false);
        showToast(context, 'A code named $code already exists', error: true);
      }
      return;
    }
    if (!mounted) return;
    Navigator.pop(
      context,
      Promo(
        code: code,
        description: _desc.text.trim(),
        isPercent: _percent,
        value: _parse(_value),
        minOrder: _parse(_min),
        maxDiscount: _percent ? _parse(_max) : 0,
        usageLimit: int.tryParse(_limit.text.trim()) ?? 0,
        expiresAt: _expires,
        isActive: _active,
        usedCount: widget.initial?.usedCount ?? 0,
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _expires ?? now.add(const Duration(days: 14)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (d != null) setState(() => _expires = DateTime(d.year, d.month, d.day, 23, 59, 59));
  }

  String? _positive(String? v, String label) {
    final n = double.tryParse((v ?? '').trim());
    if (n == null || n <= 0) return '$label must be more than 0';
    return null;
  }

  String? _optionalNumber(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return double.tryParse(v.trim()) == null || double.parse(v.trim()) < 0 ? 'Enter a valid number' : null;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return AlertDialog(
      title: Text(_isNew ? 'New promo code' : 'Edit ${widget.initial!.code}'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: TextFormField(
                    controller: _code,
                    enabled: _isNew,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')), LengthLimitingTextInputFormatter(20)],
                    decoration: const InputDecoration(labelText: 'Code', hintText: 'WELCOME10', prefixIcon: Icon(Icons.local_offer_outlined)),
                    validator: (v) => (v == null || v.trim().length < 3) ? 'At least 3 letters or numbers' : null,
                  ),
                ),
                if (_isNew) ...[
                  const SizedBox(width: 8),
                  Padding(padding: const EdgeInsets.only(top: 6), child: IconButton.filledTonal(tooltip: 'Suggest a code', onPressed: _suggest, icon: const Icon(Icons.auto_awesome_rounded))),
                ],
              ]),
              const SizedBox(height: 14),
              TextFormField(controller: _desc, decoration: const InputDecoration(labelText: 'Description (optional)', hintText: 'Welcome offer for new customers')),
              const SizedBox(height: 14),
              SegmentedButton<bool>(
                segments: const [ButtonSegment(value: true, label: Text('Percent off'), icon: Icon(Icons.percent_rounded)), ButtonSegment(value: false, label: Text('Amount off'), icon: Icon(Icons.payments_outlined))],
                selected: {_percent},
                onSelectionChanged: (s) => setState(() => _percent = s.first),
              ),
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: TextFormField(
                    controller: _value,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: _percent ? 'Percent off' : 'Amount off (${widget.currency})', suffixText: _percent ? '%' : null),
                    validator: (v) {
                      final base = _positive(v, 'Value');
                      if (base != null) return base;
                      if (_percent && double.parse(v!.trim()) > 100) return 'Cannot be more than 100%';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _min,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: 'Minimum order', hintText: 'None', prefixText: '${widget.currency} '),
                    validator: _optionalNumber,
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (_percent) ...[
                  Expanded(
                    child: TextFormField(
                      controller: _max,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: 'Max discount', hintText: 'No cap', prefixText: '${widget.currency} '),
                      validator: _optionalNumber,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: TextFormField(
                    controller: _limit,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Total uses', hintText: 'Unlimited'),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), alignment: Alignment.centerLeft),
                onPressed: _pickDate,
                icon: const Icon(Icons.event_rounded),
                label: Text(_expires == null ? 'No expiry date' : 'Expires ${DateFormat('d MMM yyyy').format(_expires!)}'),
              ),
              if (_expires != null)
                Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => setState(() => _expires = null), child: const Text('Remove expiry'))),
              SwitchListTile(contentPadding: EdgeInsets.zero, value: _active, onChanged: (v) => setState(() => _active = v), title: const Text('Active', style: TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('Customers can use this code right away', style: t.textTheme.bodySmall)),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(120, 46)),
          onPressed: _busy ? null : _submit,
          child: Text(_isNew ? 'Create code' : 'Save'),
        ),
      ],
    );
  }
}
