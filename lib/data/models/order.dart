import 'package:cloud_firestore/cloud_firestore.dart';

double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0;

class CartLine {
  const CartLine({
    required this.itemId,
    required this.name,
    required this.price,
    required this.qty,
    this.imageUrl = '',
  });

  final String itemId;
  final String name;
  final double price;
  final int qty;
  final String imageUrl;

  double get total => price * qty;

  CartLine withQty(int q) => CartLine(
      itemId: itemId, name: name, price: price, qty: q, imageUrl: imageUrl);

  factory CartLine.fromMap(Map<String, dynamic> m) => CartLine(
        itemId: (m['itemId'] ?? '') as String,
        name: (m['name'] ?? '') as String,
        price: _d(m['price']),
        qty: (m['qty'] as num?)?.toInt() ?? 1,
        imageUrl: (m['imageUrl'] ?? '') as String,
      );

  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'name': name,
        'price': price,
        'qty': qty,
        'imageUrl': imageUrl,
      };
}

/// Order lifecycle. Stored as the enum name in Firestore.
enum OrderStatus {
  placed('Placed', 'Waiting for the restaurant'),
  preparing('Preparing', 'The kitchen is cooking your food'),
  outForDelivery('On the way', 'Your rider is heading to you'),
  delivered('Delivered', 'Enjoy your meal!'),
  cancelled('Cancelled', 'This order was cancelled');

  const OrderStatus(this.label, this.hint);
  final String label;
  final String hint;

  static OrderStatus parse(String? s) => OrderStatus.values
      .firstWhere((e) => e.name == s, orElse: () => OrderStatus.placed);

  bool get isActive => this != delivered && this != cancelled;
}

class AppOrder {
  const AppOrder({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.address,
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.createdAt,
    this.paymentMethod = 'Cash on delivery',
    this.note = '',
    this.riderId = '',
    this.riderName = '',
    this.riderPhone = '',
    this.promoCode = '',
    this.promoDiscount = 0,
  });

  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String address;
  final List<CartLine> lines;
  final double subtotal;
  final double discount;
  final double tax;
  final double deliveryFee;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final String paymentMethod;
  final String note;
  final String riderId;
  final String riderName;
  final String riderPhone;
  final String promoCode;
  final double promoDiscount;

  String get shortId => '#${id.substring(0, 6).toUpperCase()}';

  factory AppOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final ts = m['createdAt'];
    return AppOrder(
      id: d.id,
      userId: (m['userId'] ?? '') as String,
      userName: (m['userName'] ?? '') as String,
      userPhone: (m['userPhone'] ?? '') as String,
      address: (m['address'] ?? '') as String,
      lines: ((m['lines'] ?? []) as List)
          .map((e) => CartLine.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      subtotal: _d(m['subtotal']),
      discount: _d(m['discount']),
      tax: _d(m['tax']),
      deliveryFee: _d(m['deliveryFee']),
      total: _d(m['total']),
      status: OrderStatus.parse(m['status'] as String?),
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
      paymentMethod: (m['paymentMethod'] ?? 'Cash on delivery') as String,
      note: (m['note'] ?? '') as String,
      riderId: (m['riderId'] ?? '') as String,
      riderName: (m['riderName'] ?? '') as String,
      riderPhone: (m['riderPhone'] ?? '') as String,
      promoCode: (m['promoCode'] ?? '') as String,
      promoDiscount: _d(m['promoDiscount']),
    );
  }

  /// Fields written when the order is created. Rider fields are set later.
  Map<String, dynamic> toCreateMap() => {
        'userId': userId,
        'userName': userName,
        'userPhone': userPhone,
        'address': address,
        'lines': lines.map((e) => e.toMap()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'tax': tax,
        'deliveryFee': deliveryFee,
        'total': total,
        'status': OrderStatus.placed.name,
        'createdAt': FieldValue.serverTimestamp(),
        'paymentMethod': paymentMethod,
        'note': note,
        'riderId': '',
        'riderName': '',
        'riderPhone': '',
        'promoCode': promoCode,
        'promoDiscount': promoDiscount,
      };
}
