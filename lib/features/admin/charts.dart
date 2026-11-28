import 'package:flutter/material.dart';

import 'web_skin.dart';

/// Vertical bar chart with grid lines, a value axis and hover tooltips.
class BarChartPro extends StatelessWidget {
  const BarChartPro({
    super.key,
    required this.values,
    required this.labels,
    required this.color,
    required this.format,
    this.height = 240,
    this.labelEvery = 1,
    this.highlightLast = true,
  });

  final List<double> values;
  final List<String> labels;
  final Color color;
  final String Function(double) format;
  final double height;
  final int labelEvery;
  final bool highlightLast;

  /// Rounds [v] up to a "nice" axis maximum divisible into 4 ticks.
  static double niceMax(double v) {
    if (v <= 0) return 4;
    var magnitude = 1.0;
    while (v > magnitude * 40) {
      magnitude *= 10;
    }
    while (v < magnitude * 4 && magnitude > 0.01) {
      magnitude /= 10;
    }
    for (final m in const [4.0, 8.0, 10.0, 20.0, 40.0]) {
      if (v <= magnitude * m) return magnitude * m;
    }
    return v;
  }

  static String compact(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1)}k';
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.55);
    final peak = values.fold<double>(0, (a, b) => b > a ? b : a);
    final top = niceMax(peak);
    const axisW = 44.0;
    const labelH = 26.0;
    return SizedBox(
      height: height,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: axisW,
          child: Padding(
            padding: const EdgeInsets.only(bottom: labelH),
            child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var i = 4; i >= 0; i--) Text(compact(top * i / 4), style: t.textTheme.labelSmall?.copyWith(color: muted)),
            ]),
          ),
        ),
        Expanded(
          child: Stack(children: [
            Positioned.fill(
              bottom: labelH,
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (var i = 0; i < 5; i++) Divider(height: 1, color: t.colorScheme.outlineVariant.withValues(alpha: 0.7)),
              ]),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Tooltip(
                    message: '${labels[i]}: ${format(values[i])}',
                    child: Column(children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            widthFactor: values.length > 40 ? 0.7 : 0.58,
                            heightFactor: values[i] <= 0 ? 0.008 : (values[i] / top).clamp(0.015, 1.0),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: (!highlightLast || i == values.length - 1) ? Skin.gradient(color) : null,
                                color: (!highlightLast || i == values.length - 1) ? null : color.withValues(alpha: 0.28),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: labelH,
                        child: Center(
                          child: i % labelEvery == 0
                              ? OverflowBox(
                                  maxWidth: 60,
                                  child: Text(labels[i], maxLines: 1, softWrap: false, style: t.textTheme.labelSmall?.copyWith(color: muted)),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ]),
                  ),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// One row of a horizontal ranking list.
class RankItem {
  const RankItem(this.label, this.value, this.valueText, {this.sub});
  final String label;
  final double value;
  final String valueText;
  final String? sub;
}

/// Ranked horizontal bars (top products, status split, ...).
class RankList extends StatelessWidget {
  const RankList({super.key, required this.items, required this.color, this.emptyText = 'No data yet'});
  final List<RankItem> items;
  final Color color;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.6);
    if (items.isEmpty) {
      return Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(emptyText, style: TextStyle(color: muted)));
    }
    final peak = items.fold<double>(0, (a, b) => b.value > a ? b.value : a);
    return Column(children: [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: color.withValues(alpha: i == 0 ? 0.2 : 0.1), borderRadius: BorderRadius.circular(9)),
              child: Text('${i + 1}', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(items[i].label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
                  Text(items[i].valueText, style: const TextStyle(fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: peak == 0 ? 0 : items[i].value / peak,
                    minHeight: 7,
                    backgroundColor: color.withValues(alpha: 0.1),
                    color: color,
                  ),
                ),
                if (items[i].sub != null)
                  Padding(padding: const EdgeInsets.only(top: 3), child: Text(items[i].sub!, style: t.textTheme.labelSmall?.copyWith(color: muted))),
              ]),
            ),
          ]),
        ),
    ]);
  }
}

/// Small tinted call-out used for auto-generated highlights.
class Highlight extends StatelessWidget {
  const Highlight({super.key, required this.icon, required this.title, required this.text, required this.color});
  final IconData icon;
  final String title;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: t.brightness == Brightness.dark ? 0.14 : 0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(13)),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6), fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ]),
        ),
      ]),
    );
  }
}

/// Range switch (7D / 30D / 90D) styled like the mockups.
class RangeSwitch extends StatelessWidget {
  const RangeSwitch({super.key, required this.days, required this.onChanged, this.options = const [7, 30, 90]});
  final int days;
  final ValueChanged<int> onChanged;
  final List<int> options;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: softCard(context, radius: 30),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final d in options)
          GestureDetector(
            onTap: () => onChanged(d),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                decoration: BoxDecoration(
                  gradient: d == days ? Skin.gradient(cs.primary) : null,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text('${d}D',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: d == days ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.7))),
              ),
            ),
          ),
      ]),
    );
  }
}
