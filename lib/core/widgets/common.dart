import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/models/order.dart';
import '../theme/app_theme.dart';
import '../../features/admin/web_skin.dart';

void showToast(BuildContext context, String message, {bool error = false}) {
  final scheme = Theme.of(context).colorScheme;
  final m = ScaffoldMessenger.maybeOf(context);
  m?.hideCurrentSnackBar();
  m?.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            error ? Icons.error_outline : Icons.check_circle_outline,
            color: error ? scheme.onError : scheme.onInverseSurface,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: error ? scheme.error : scheme.inverseSurface,
    ),
  );
}

/// Centers content and caps its width on large screens (web/tablet).
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.child, this.width = 640});
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}

/// Asks Cloudinary for an automatically sized, compressed, best-format copy of
/// an image so lists load fast on slow mobile data and stay sharp on dense screens.
String optimizedImageUrl(String url, double logicalWidth, double dpr) {
  const marker = '/image/upload/';
  if (!url.contains('res.cloudinary.com') || !url.contains(marker)) return url;
  final i = url.indexOf(marker) + marker.length;
  final rest = url.substring(i);
  // Already has a transformation (e.g. "w_200,..." or "f_auto/").
  if (RegExp(r'^[a-z]{1,3}_[^/]*/').hasMatch(rest)) return url;
  final px = ((logicalWidth * dpr) / 100).ceil() * 100;
  final w = px.clamp(200, 1600);
  return '${url.substring(0, i)}f_auto,q_auto:good,c_limit,w_$w/$rest';
}

class NetImage extends StatelessWidget {
  const NetImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.radius = 0,
    this.icon = Icons.restaurant,
  });
  final String url;
  final BoxFit fit;
  final double radius;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final placeholder = Container(
      color: scheme.surfaceContainer,
      alignment: Alignment.center,
      child: Icon(
        icon,
        color: scheme.onSurface.withValues(alpha: 0.25),
        size: 28,
      ),
    );
    final child = url.isEmpty
        ? placeholder
        : LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth.isFinite ? c.maxWidth : 600.0;
              return CachedNetworkImage(
                imageUrl: optimizedImageUrl(url, w, dpr),
                fit: fit,
                width: double.infinity,
                height: double.infinity,
                memCacheWidth: (w * dpr).round().clamp(100, 1600),
                fadeInDuration: const Duration(milliseconds: 180),
                placeholder: (_, __) =>
                    Container(color: scheme.surfaceContainer),
                errorWidget: (_, __, ___) => placeholder,
              );
            },
          );
    return radius > 0
        ? ClipRRect(borderRadius: BorderRadius.circular(radius), child: child)
        : child;
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: t.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: t.colorScheme.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: t.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: t.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView(this.error, {super.key});
  final Object? error;

  @override
  Widget build(BuildContext context) => EmptyView(
    icon: Icons.wifi_off_rounded,
    title: 'Something went wrong',
    message: '$error'.contains('permission-denied')
        ? 'You do not have access to this data.'
        : 'Check your connection and try again.',
  );
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => kWebSkin
      ? GradientButton(
          label: label,
          icon: icon,
          busy: busy,
          onPressed: onPressed,
        )
      : FilledButton(
          onPressed: busy ? null : onPressed,
          child: busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(label),
                  ],
                ),
        );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final OrderStatus status;

  static Color colorOf(OrderStatus s) => switch (s) {
    OrderStatus.placed => const Color(0xFF3B82F6),
    OrderStatus.preparing => const Color(0xFFF59E0B),
    OrderStatus.outForDelivery => const Color(0xFF8B5CF6),
    OrderStatus.delivered => const Color(0xFF16A34A),
    OrderStatus.cancelled => const Color(0xFFE5484D),
  };

  @override
  Widget build(BuildContext context) {
    final c = colorOf(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}

/// Labelled text field with consistent spacing.
class Field extends StatelessWidget {
  const Field({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.keyboard,
    this.obscure = false,
    this.maxLines = 1,
    this.validator,
    this.suffix,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final TextInputType? keyboard;
  final bool obscure;
  final int maxLines;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboard,
      obscureText: obscure,
      maxLines: obscure ? 1 : maxLines,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon == null ? null : Icon(icon, size: 20),
        suffixIcon: suffix,
      ),
    ),
  );
}

String? requiredField(String? v, [String label = 'This field']) =>
    (v == null || v.trim().isEmpty) ? '$label is required' : null;

String? validEmail(String? v) {
  if (v == null || v.trim().isEmpty) return 'Email is required';
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
      ? null
      : 'Enter a valid email';
}

String? validPassword(String? v) =>
    (v == null || v.length < 6) ? 'At least 6 characters' : null;

Future<bool> confirm(
  BuildContext context,
  String title,
  String message, {
  String action = 'Confirm',
  bool danger = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(88, 44),
            backgroundColor: danger ? Theme.of(ctx).colorScheme.error : null,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return r ?? false;
}
