import 'package:flutter/material.dart';

import '../../core/widgets/common.dart';
import 'web_skin.dart';

/// Shared building blocks of the web admin panel (sidebar, page header, KPI cards).
/// Title row at the top of every admin page.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.artName,
  });
  final String? artName;
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: t.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            fontSize: narrow ? 26 : 36,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: artName != null && !narrow ? 36 : 20),
      child: narrow || actions.isEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                text,
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 10, children: actions),
                ],
              ],
            )
          : Row(
              crossAxisAlignment: artName == null
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.center,
              children: [
                Expanded(child: text),
                if (artName != null)
                  SizedBox(
                    width: 190,
                    height: 96,
                    child: OverflowBox(
                      maxHeight: 190,
                      maxWidth: 190,
                      child: FoodArt(name: artName!, size: 150),
                    ),
                  ),
                const SizedBox(width: 16),
                Wrap(spacing: 10, runSpacing: 10, children: actions),
              ],
            ),
    );
  }
}

/// Headline number with an icon chip, used on dashboards.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.hint,
    this.spark,
    this.watermark,
  });
  final List<double>? spark;
  final IconData? watermark;
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final dark = t.brightness == Brightness.dark;
    final muted = t.colorScheme.onSurface.withValues(alpha: 0.62);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: dark ? 0.12 : 0.075),
            dark ? const Color(0xFF1A1D23) : Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: dark ? 0.0 : 0.10),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (watermark != null)
            Positioned(
              right: 6,
              bottom: -14,
              child: Icon(
                watermark,
                size: 92,
                color: color.withValues(alpha: 0.13),
              ),
            ),
          if (spark != null)
            Positioned(
              right: 16,
              top: 12,
              child: Spark(values: spark!, color: color, width: 56, height: 24),
            ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(right: spark != null ? 60 : 0),
                        child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.bodySmall?.copyWith(
                          color: muted,
                          fontWeight: FontWeight.w600,
                        ),
                      )),
                      const SizedBox(height: 2),
                      Padding(
                        padding: EdgeInsets.zero,
                        child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          style: t.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      )),
                      if (hint != null)
                        Padding(
                          padding: EdgeInsets.zero,
                          child: Text(
                            hint!,
                            style: t.textTheme.labelSmall?.copyWith(
                              color: muted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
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

class NavEntry {
  const NavEntry(this.icon, this.selectedIcon, this.label, {this.badge = 0});
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badge;
}

/// Dark navigation sidebar of the web panel.
class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.brandName,
    required this.brandLogoUrl,
    required this.brandColor,
    required this.entries,
    required this.selected,
    required this.onSelect,
    required this.userName,
    required this.userRole,
    required this.onSignOut,
    this.onBack,
    this.footerNote,
  });
  final String brandName;
  final String brandLogoUrl;
  final Color brandColor;
  final List<NavEntry> entries;
  final int selected;
  final ValueChanged<int> onSelect;
  final String userName;
  final String userRole;
  final VoidCallback? onSignOut;
  final VoidCallback? onBack;
  final String? footerNote;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final muted = cs.onSurface.withValues(alpha: 0.62);
    return Container(
      width: 272,
      decoration: BoxDecoration(
        color: t.brightness == Brightness.dark
            ? const Color(0xFF14161B).withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.55),
        border: Border(
          right: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: brandColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: brandColor.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: brandLogoUrl.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(7),
                            child: BrandMark(size: 30, color: brandColor),
                          )
                        : NetImage(brandLogoUrl),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          brandName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          footerNote ?? 'Restaurant console',
                          style: t.textTheme.labelSmall?.copyWith(color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (onBack != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: muted,
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('All restaurants'),
                ),
              ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (var i = 0; i < entries.length; i++)
                    _Item(
                      entry: entries[i],
                      active: i == selected,
                      color: cs.primary,
                      onTap: () => onSelect(i),
                    ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: softCard(context, radius: 40),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: brandColor.withValues(alpha: 0.14),
                    child: Text(
                      userName.isEmpty
                          ? '?'
                          : userName.characters.first.toUpperCase(),
                      style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName.isEmpty ? 'Account' : userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          userRole,
                          style: t.textTheme.labelSmall?.copyWith(color: muted),
                        ),
                      ],
                    ),
                  ),
                  if (onSignOut != null)
                    IconButton(
                      tooltip: 'Sign out',
                      onPressed: onSignOut,
                      icon: Icon(Icons.logout_rounded, size: 20, color: muted),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Item extends StatefulWidget {
  const _Item({
    required this.entry,
    required this.active,
    required this.color,
    required this.onTap,
  });
  final NavEntry entry;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final active = widget.active;
    final cs = Theme.of(context).colorScheme;
    final onP =
        ThemeData.estimateBrightnessForColor(cs.primary) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final fg = active ? onP : cs.onSurface.withValues(alpha: 0.72);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (active)
            Positioned(
              left: -12,
              top: 10,
              bottom: 10,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(4),
                  ),
                ),
              ),
            ),
          MouseRegion(
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: widget.onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  gradient: active ? Skin.gradient(widget.color) : null,
                  color: active
                      ? null
                      : _hover
                      ? widget.color.withValues(alpha: 0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: widget.color.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(active ? e.selectedIcon : e.icon, size: 21, color: fg),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        e.label,
                        style: TextStyle(
                          color: fg,
                          fontWeight: active
                              ? FontWeight.w800
                              : FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (e.badge > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: active ? Colors.white : widget.color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${e.badge}',
                          style: TextStyle(
                            color: active ? widget.color : cs.onPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
