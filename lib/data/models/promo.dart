import 'package:cloud_firestore/cloud_firestore.dart';

double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0;

/// A discount code a restaurant gives to customers. Stored at
/// `restaurants/{id}/promos/{CODE}` (the document id is the code itself).
class Promo {
  const Promo({
    required this.code,
    this.description = '',
    this.isPercent = true,
    this.value = 10,
    this.minOrder = 0,
    this.maxDiscount = 0,
    this.usageLimit = 0,
    this.usedCount = 0,
    this.expiresAt,
    this.isActive = true,
    this.createdAt,
  });

  final String code;
  final String description;

  /// Percentage off when true, otherwise a fixed amount off.
  final bool isPercent;
  final double value;
  final double minOrder;

  /// Cap for percentage codes (0 = no cap).
  final double maxDiscount;

  /// Total redemptions allowed (0 = unlimited).
  final int usageLimit;
  final int usedCount;
  final DateTime? expiresAt;
  final bool isActive;
  final DateTime? createdAt;

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get isUsedUp => usageLimit > 0 && usedCount >= usageLimit;
  bool get isLive => isActive && !isExpired && !isUsedUp;

  /// Why the code cannot be used for a cart worth [subtotal], or null if it can.
  String? problem(double subtotal, String Function(num) money) {
    if (!isActive) return 'This code is not active';
    if (isExpired) return 'This code has expired';
    if (isUsedUp) return 'This code has been fully redeemed';
    if (minOrder > 0 && subtotal < minOrder) {
      return 'Add ${money(minOrder - subtotal)} more to use this code (minimum ${money(minOrder)})';
    }
    return null;
  }

  /// Discount this code gives on [base] (never more than [base]).
  double discountFor(double base) {
    if (base <= 0) return 0;
    var d = isPercent ? base * value / 100 : value;
    if (isPercent && maxDiscount > 0 && d > maxDiscount) d = maxDiscount;
    return d > base ? base : d;
  }

  String describe(String Function(num) money) {
    final off = isPercent ? '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)}% off' : '${money(value)} off';
    final parts = <String>[off];
    if (isPercent && maxDiscount > 0) parts.add('up to ${money(maxDiscount)}');
    if (minOrder > 0) parts.add('min ${money(minOrder)}');
    return parts.join('  -  ');
  }

  Promo copyWith({
    String? code,
    String? description,
    bool? isPercent,
    double? value,
    double? minOrder,
    double? maxDiscount,
    int? usageLimit,
    int? usedCount,
    DateTime? expiresAt,
    bool clearExpiry = false,
    bool? isActive,
  }) =>
      Promo(
        code: code ?? this.code,
        description: description ?? this.description,
        isPercent: isPercent ?? this.isPercent,
        value: value ?? this.value,
        minOrder: minOrder ?? this.minOrder,
        maxDiscount: maxDiscount ?? this.maxDiscount,
        usageLimit: usageLimit ?? this.usageLimit,
        usedCount: usedCount ?? this.usedCount,
        expiresAt: clearExpiry ? null : (expiresAt ?? this.expiresAt),
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );

  factory Promo.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final exp = m['expiresAt'];
    final made = m['createdAt'];
    return Promo(
      code: d.id,
      description: (m['description'] ?? '') as String,
      isPercent: (m['type'] ?? 'percent') == 'percent',
      value: _d(m['value']),
      minOrder: _d(m['minOrder']),
      maxDiscount: _d(m['maxDiscount']),
      usageLimit: (m['usageLimit'] as num?)?.toInt() ?? 0,
      usedCount: (m['usedCount'] as num?)?.toInt() ?? 0,
      expiresAt: exp is Timestamp ? exp.toDate() : null,
      isActive: (m['isActive'] ?? true) as bool,
      createdAt: made is Timestamp ? made.toDate() : null,
    );
  }

  /// Fields the owner edits (usage counters are never overwritten from here).
  Map<String, dynamic> toEditableMap() => {
        'description': description,
        'type': isPercent ? 'percent' : 'fixed',
        'value': value,
        'minOrder': minOrder,
        'maxDiscount': maxDiscount,
        'usageLimit': usageLimit,
        'expiresAt': expiresAt == null ? null : Timestamp.fromDate(expiresAt!),
        'isActive': isActive,
      };
}
