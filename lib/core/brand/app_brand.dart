import 'package:flutter/material.dart';

/// Which product brand the app wears. To go back to the old name, change
/// [preset] to `BrandPreset.onebite` (or run `tools\set_brand.ps1 onebite`,
/// which also swaps the launcher icon and splash).
enum BrandPreset { niwala, onebite }

class AppBrand {
  AppBrand._();

  static const BrandPreset preset = BrandPreset.niwala;

  static bool get _n => preset == BrandPreset.niwala;

  static String get name => _n ? 'Niwala' : 'OneBite';
  static String get tagline =>
      _n ? 'Good food, delivered' : 'Order food from places near you';
  static Color get color =>
      _n ? const Color(0xFFE4572E) : const Color(0xFF0D9488);

  /// Deep-link scheme used in QR codes. Both schemes are always accepted.
  static String get scheme => _n ? 'niwala' : 'onebite';
  static const acceptedSchemes = ['niwala', 'onebite'];

  /// Product logo, used before a restaurant is chosen.
  static Widget logo({double size = 56}) {
    if (_n) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset(
          'assets/brand/logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.26),
      ),
      child: Icon(
        Icons.lunch_dining_rounded,
        color: Colors.white,
        size: size * 0.56,
      ),
    );
  }
}
