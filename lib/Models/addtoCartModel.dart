class CartItemModel{
  String? itemId;
  String? itemName;
  String? itemPrice;
  String? itemImage;
  String? itemType;
  int? quantity;
  bool? extraCheese;
  double? totalPrice;

  CartItemModel(
      {this.itemId,
        this.itemName,
        this.itemPrice,
        this.itemImage,
        this.itemType,
        this.quantity,
        this.extraCheese,
        this.totalPrice,


      });

  CartItemModel.fromJson(Map<String, dynamic> json) {
    itemId = json['itemId'];
    itemName = json['itemName'];
    itemPrice = json['itemPrice'];
    itemImage = json['itemImage'];
    itemType = json['itemType'];
    quantity = json['quantity'];
    extraCheese = json['extraCheese'];
    totalPrice = json['totalPrice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['itemId'] = this.itemId;
    data['itemName'] = this.itemName;
    data['itemPrice'] = this.itemPrice;
    data['itemImage'] = this.itemImage;
    data['itemType'] = this.itemType;
    data['quantity'] = this.quantity;
    data['extraCheese'] = this.extraCheese;
    data['totalPrice'] = this.totalPrice;
    return data;
  }
}