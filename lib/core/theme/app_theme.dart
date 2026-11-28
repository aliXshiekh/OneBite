import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../brand/app_brand.dart';

/// The soft web-console look. Disable with --dart-define=WEB_SKIN=false (used to
/// capture true phone-style screens from a web build).
const bool kWebSkin = kIsWeb && bool.fromEnvironment('WEB_SKIN', defaultValue: true);

/// Builds the Material 3 theme for a brand color in light or dark mode.
class AppTheme {
  AppTheme._();

  static final defaultBrand = AppBrand.color;

  static Color _readable(Color c, Brightness b) {
    // Keep the brand recognisable but ensure enough contrast on the surface.
    final hsl = HSLColor.fromColor(c);
    if (b == Brightness.dark && hsl.lightness < 0.55) {
      return hsl.withLightness(0.62).toColor();
    }
    if (b == Brightness.light && hsl.lightness > 0.7) {
      return hsl.withLightness(0.5).toColor();
    }
    return c;
  }

  static ThemeData build(Brightness brightness, {Color? brand, Color? accent}) {
    final dark = brightness == Brightness.dark;
    final primary = _readable(brand ?? defaultBrand, brightness);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: brand ?? defaultBrand,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary:
              ThemeData.estimateBrightnessForColor(primary) == Brightness.dark
              ? Colors.white
              : Colors.black,
          secondary: accent ?? primary,
          surface: dark ? const Color(0xFF16181D) : Colors.white,
          surfaceContainerLowest: dark
              ? const Color(0xFF0F1115)
              : const Color(0xFFF7F7F9),
          surfaceContainerLow: dark
              ? const Color(0xFF1B1E24)
              : const Color(0xFFF2F3F6),
          surfaceContainer: dark
              ? const Color(0xFF20242B)
              : const Color(0xFFEDEEF2),
          outlineVariant: dark
              ? const Color(0xFF2E333C)
              : const Color(0xFFE3E5EA),
          error: const Color(0xFFE5484D),
        );

    final base = ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      useMaterial3: true,
    );
    final text = base.textTheme.apply(
      fontFamily: 'PlusJakartaSans',
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(kWebSkin ? 28 : 14),
      borderSide: BorderSide(color: c, width: w),
    );

    final web = kWebSkin;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(web ? 40 : 14),
    );
    return base.copyWith(
      scaffoldBackgroundColor: web
          ? Colors.transparent
          : scheme.surfaceContainerLowest,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: web
            ? Colors.transparent
            : scheme.surfaceContainerLowest,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: web ? 3 : 0,
        shadowColor: web ? primary.withValues(alpha: dark ? 0.0 : 0.16) : null,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(web ? 22 : 18),
          side: web
              ? BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))
              : BorderSide(color: scheme.outlineVariant),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: scheme.onPrimary,
        elevation: web ? 6 : null,
        extendedTextStyle: text.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        shape: web ? const StadiumBorder() : null,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: web ? scheme.surface : scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary, 1.6),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 1.6),
        hintStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.45)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: shape,
          elevation: web ? 4 : 0,
          shadowColor: primary.withValues(alpha: 0.4),
          textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: shape,
          backgroundColor: web ? scheme.surface : null,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        selectedIconTheme: IconThemeData(color: scheme.primary),
        selectedLabelTextStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(web ? 28 : 22),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
