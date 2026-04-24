class BurgerModel {
  String? id;
  String? name;
  String? description;
  String? price;
  String? imageUrl;
  String? prepTime;
  String? category;
  bool? isAvailable;
  String? createdAt;

  BurgerModel(
      {this.id,
        this.name,
        this.description,
        this.price,
        this.imageUrl,
        this.prepTime,
        this.category,
        this.isAvailable,
        this.createdAt});

  BurgerModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    id = docId ?? json['id'];
    name = json['name'];
    description = json['description'];
    price = json['price'];
    imageUrl = json['imageUrl'];
    prepTime = json['prepTime'];
    category = json['category'];
    isAvailable = json['isAvailable'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['description'] = this.description;
    data['price'] = this.price;
    data['imageUrl'] = this.imageUrl;
    data['prepTime'] = this.prepTime;
    data['category'] = this.category;
    data['isAvailable'] = this.isAvailable;
    data['createdAt'] = this.createdAt;
    return data;
  }
}