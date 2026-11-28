import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

import '../../data/models/promo.dart';

/// A restaurant (tenant) on the platform. All branding and business rules that
/// differ per restaurant live here and are editable by the restaurant admin.
class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.code,
    this.tagline = '',
    this.logoUrl = '',
    this.bannerUrl = '',
    this.primaryColor = 0xFFE4572E,
    this.secondaryColor = 0xFF1B1F3B,
    this.currency = 'Rs',
    this.phone = '',
    this.address = '',
    this.deliveryFee = 0,
    this.freeDeliveryAbove = 0,
    this.discountPercent = 0,
    this.taxPercent = 0,
    this.minOrder = 0,
    this.isOpen = true,
    this.isActive = true,
    this.ownerUid = '',
  });

  final String id;
  final String name;
  final String code;
  final String tagline;
  final String logoUrl;
  final String bannerUrl;
  final int primaryColor;
  final int secondaryColor;
  final String currency;
  final String phone;
  final String address;
  final double deliveryFee;

  /// Orders at or above this subtotal get free delivery. 0 disables it.
  final double freeDeliveryAbove;
  final double discountPercent;
  final double taxPercent;
  final double minOrder;
  final bool isOpen;
  final bool isActive;
  final String ownerUid;

  Color get primary => Color(primaryColor);
  Color get secondary => Color(secondaryColor);

  String money(num v) {
    final s = NumberFormat(v == v.roundToDouble() ? '#,##0' : '#,##0.00').format(v);
    return '$currency $s';
  }

  /// Pricing for a given cart subtotal.
  Pricing pricing(double subtotal, {Promo? promo}) {
    final discount = subtotal * discountPercent / 100;
    var afterDiscount = subtotal - discount;
    // A promo code applies after the restaurant's own discount, before tax.
    final promoOk = promo != null && promo.problem(subtotal, money) == null;
    final promoDiscount = promoOk ? promo.discountFor(afterDiscount) : 0.0;
    afterDiscount -= promoDiscount;
    final tax = afterDiscount * taxPercent / 100;
    final free = freeDeliveryAbove > 0 && subtotal >= freeDeliveryAbove;
    final delivery = free ? 0.0 : deliveryFee;
    return Pricing(
      subtotal: subtotal,
      discount: discount,
      tax: tax,
      delivery: delivery,
      total: afterDiscount + tax + delivery,
      promoCode: promoOk ? promo.code : '',
      promoDiscount: promoDiscount,
    );
  }

  factory Restaurant.fromMap(String id, Map<String, dynamic> m) {
    double d(dynamic v) =>
        (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0;
    return Restaurant(
      id: id,
      name: (m['name'] ?? '') as String,
      code: (m['code'] ?? '') as String,
      tagline: (m['tagline'] ?? '') as String,
      logoUrl: (m['logoUrl'] ?? '') as String,
      bannerUrl: (m['bannerUrl'] ?? '') as String,
      primaryColor: (m['primaryColor'] as num?)?.toInt() ?? 0xFFE4572E,
      secondaryColor: (m['secondaryColor'] as num?)?.toInt() ?? 0xFF1B1F3B,
      currency: (m['currency'] ?? 'Rs') as String,
      phone: (m['phone'] ?? '') as String,
      address: (m['address'] ?? '') as String,
      deliveryFee: d(m['deliveryFee']),
      freeDeliveryAbove: d(m['freeDeliveryAbove']),
      discountPercent: d(m['discountPercent']),
      taxPercent: d(m['taxPercent']),
      minOrder: d(m['minOrder']),
      isOpen: (m['isOpen'] ?? true) as bool,
      isActive: (m['isActive'] ?? true) as bool,
      ownerUid: (m['ownerUid'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'code': code,
    'tagline': tagline,
    'logoUrl': logoUrl,
    'bannerUrl': bannerUrl,
    'primaryColor': primaryColor,
    'secondaryColor': secondaryColor,
    'currency': currency,
    'phone': phone,
    'address': address,
    'deliveryFee': deliveryFee,
    'freeDeliveryAbove': freeDeliveryAbove,
    'discountPercent': discountPercent,
    'taxPercent': taxPercent,
    'minOrder': minOrder,
    'isOpen': isOpen,
    'isActive': isActive,
    'ownerUid': ownerUid,
  };

  Restaurant copyWith({
    String? name,
    String? tagline,
    String? logoUrl,
    String? bannerUrl,
    int? primaryColor,
    int? secondaryColor,
    String? currency,
    String? phone,
    String? address,
    double? deliveryFee,
    double? freeDeliveryAbove,
    double? discountPercent,
    double? taxPercent,
    double? minOrder,
    bool? isOpen,
    bool? isActive,
    String? ownerUid,
  }) => Restaurant(
    id: id,
    code: code,
    name: name ?? this.name,
    tagline: tagline ?? this.tagline,
    logoUrl: logoUrl ?? this.logoUrl,
    bannerUrl: bannerUrl ?? this.bannerUrl,
    primaryColor: primaryColor ?? this.primaryColor,
    secondaryColor: secondaryColor ?? this.secondaryColor,
    currency: currency ?? this.currency,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    deliveryFee: deliveryFee ?? this.deliveryFee,
    freeDeliveryAbove: freeDeliveryAbove ?? this.freeDeliveryAbove,
    discountPercent: discountPercent ?? this.discountPercent,
    taxPercent: taxPercent ?? this.taxPercent,
    minOrder: minOrder ?? this.minOrder,
    isOpen: isOpen ?? this.isOpen,
    isActive: isActive ?? this.isActive,
    ownerUid: ownerUid ?? this.ownerUid,
  );
}

class Pricing {
  const Pricing({
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.delivery,
    required this.total,
    this.promoCode = '',
    this.promoDiscount = 0,
  });
  final String promoCode;
  final double promoDiscount;
  final double subtotal;
  final double discount;
  final double tax;
  final double delivery;
  final double total;
}
