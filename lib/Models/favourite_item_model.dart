class FavoriteItemModel {
  String? itemId;
  String? itemName;
  String? itemPrice;
  String? itemImage;
  String? itemType;      // "pizza", "burger", etc.
  String? description;
  String? prepTime;
  String? addedAt;

  FavoriteItemModel({
    this.itemId,
    this.itemName,
    this.itemPrice,
    this.itemImage,
    this.itemType,
    this.description,
    this.prepTime,
    this.addedAt,
  });

  // Convert to Map (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'itemPrice': itemPrice,
      'itemImage': itemImage,
      'itemType': itemType,
      'description': description,
      'prepTime': prepTime,
      'addedAt': addedAt,
    };
  }

  // Create from Map (from Firestore)
  factory FavoriteItemModel.fromJson(Map<String, dynamic> json) {
    return FavoriteItemModel(
      itemId: json['itemId'],
      itemName: json['itemName'],
      itemPrice: json['itemPrice'],
      itemImage: json['itemImage'],
      itemType: json['itemType'],
      description: json['description'],
      prepTime: json['prepTime'],
      addedAt: json['addedAt'],
    );
  }
}