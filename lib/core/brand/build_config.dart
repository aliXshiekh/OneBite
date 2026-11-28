/// Build-time switch between the two ways of selling the product.
///
/// * Shared app (default): the customer enters a restaurant code / scans a QR.
/// * Dedicated app: built with `--dart-define=RESTAURANT_CODE=XYZ`. It opens
///   straight into that restaurant and never shows the code screen.
///
/// Logo and colors are always read live from the restaurant's document, so a
/// dedicated app only needs its own name, icon and store listing.
class BuildConfig {
  BuildConfig._();

  static const String dedicatedCode = String.fromEnvironment('RESTAURANT_CODE');

  static bool get isDedicated => dedicatedCode.trim().isNotEmpty;
}
