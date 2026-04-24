class OrderModel {
  String? orderId;
  String? userId;
  String? userName;
  String? userEmail;
  String? userAddress;
  String? userPhone;
  Map<String, dynamic>? deliveryInfo;
  List<Map<String, dynamic>> items;
  double subtotal;
  double deliveryFee;
  double grandTotal;
  String status;        // "OrderPlaced", "BeingPrepared", "OrderDelivered", "cancelled"
  bool isDelivered;
  String? createdAt;
  String? paymentMethod;
  String? orderNotes;
  String? deliveryPersonName;
  String? deliveryPersonPhone;
  String? deliveryPersonId;

  OrderModel({
    this.orderId,
    this.userId,
    this.userName,
    this.userEmail,
    this.userAddress,
    this.userPhone,
    this.deliveryInfo,
    required this.items,
    required this.subtotal,
    this.deliveryFee = 2.0,
    required this.grandTotal,
    this.status = 'OrderPlaced',
    this.isDelivered = false,
    this.createdAt,
    this.paymentMethod,
    this.orderNotes,
    this.deliveryPersonName,
    this.deliveryPersonPhone,
    this.deliveryPersonId,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json, String docId) {
    return OrderModel(
      orderId: docId,
      userId: json['userId'],
      userName: json['userName'],
      userEmail: json['userEmail'],
      userAddress: json['userAddress'],
      userPhone: json['userPhone'],
      deliveryInfo: json['deliveryInfo'] != null            // ✅ add this
          ? Map<String, dynamic>.from(json['deliveryInfo'])
          : null,
      items: List<Map<String, dynamic>>.from(json['items'] ?? []),
      subtotal: (json['subtotal'] ?? 0.0).toDouble(),
      deliveryFee: (json['deliveryFee'] ?? 2.0).toDouble(),
      grandTotal: (json['grandTotal'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'OrderPlaced',
      isDelivered: json['isDelivered'] ?? false,
      createdAt: json['createdAt'],
      paymentMethod: json['paymentMethod'],
      orderNotes: json['orderNotes'],
      deliveryPersonName: json['deliveryPersonName'],
      deliveryPersonPhone: json['deliveryPersonPhone'],
      deliveryPersonId: json['deliveryPersonId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userAddress': userAddress,
      'userPhone': userPhone,
      'deliveryInfo': deliveryInfo,
      'items': items,
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'grandTotal': grandTotal,
      'status': status,
      'isDelivered': isDelivered,
      'createdAt': createdAt,
      'paymentMethod': paymentMethod,
      'orderNotes': orderNotes,
      'deliveryPersonName': deliveryPersonName,
      'deliveryPersonPhone': deliveryPersonPhone,
      'deliveryPersonId': deliveryPersonId,
    };
  }
}