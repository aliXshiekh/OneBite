import 'package:cloud_firestore/cloud_firestore.dart';

double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0;

class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.name,
    this.imageUrl = '',
    this.sort = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String imageUrl;
  final int sort;
  final bool isActive;

  factory MenuCategory.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return MenuCategory(
      id: d.id,
      name: (m['name'] ?? '') as String,
      imageUrl: (m['imageUrl'] ?? '') as String,
      sort: (m['sort'] as num?)?.toInt() ?? 0,
      isActive: (m['isActive'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'imageUrl': imageUrl,
        'sort': sort,
        'isActive': isActive,
      };
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.price,
    this.description = '',
    this.imageUrl = '',
    this.prepTime = '',
    this.oldPrice = 0,
    bool isAvailable = true,
    this.soldOutUntil,
    this.isFeatured = false,
  }) : availableFlag = isAvailable;

  final String id;
  final String categoryId;
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final String prepTime;

  /// Original price shown struck-through when higher than [price].
  final double oldPrice;
  /// The owner's on/off switch for the item.
  final bool availableFlag;

  /// Temporary sold-out: the item returns on its own after this moment.
  final DateTime? soldOutUntil;
  final bool isFeatured;

  bool get isSoldOutTemporarily => soldOutUntil != null && DateTime.now().isBefore(soldOutUntil!);

  /// What customers see: available only if switched on and not temporarily sold out.
  bool get isAvailable => availableFlag && !isSoldOutTemporarily;

  bool get onSale => oldPrice > price;

  factory MenuItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return MenuItem(
      id: d.id,
      categoryId: (m['categoryId'] ?? '') as String,
      name: (m['name'] ?? '') as String,
      price: _d(m['price']),
      description: (m['description'] ?? '') as String,
      imageUrl: (m['imageUrl'] ?? '') as String,
      prepTime: (m['prepTime'] ?? '') as String,
      oldPrice: _d(m['oldPrice']),
      isAvailable: (m['isAvailable'] ?? true) as bool,
      soldOutUntil: m['soldOutUntil'] is Timestamp ? (m['soldOutUntil'] as Timestamp).toDate() : null,
      isFeatured: (m['isFeatured'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toMap() => {
        'categoryId': categoryId,
        'name': name,
        'price': price,
        'description': description,
        'imageUrl': imageUrl,
        'prepTime': prepTime,
        'oldPrice': oldPrice,
        'isAvailable': availableFlag,
        'soldOutUntil': soldOutUntil == null ? null : Timestamp.fromDate(soldOutUntil!),
        'isFeatured': isFeatured,
      };
}
