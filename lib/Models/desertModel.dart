class DesertModel {
  String? id;
  String? name;
  String? description;
  String? price;
  String? imageUrl;
  String? prepTime;
  String? category;
  String? servingSize;
  String? calories;
  bool? isAvailable;
  String? createdAt;

  DesertModel({
    this.id,
    this.name,
    this.description,
    this.price,
    this.imageUrl,
    this.prepTime,
    this.category,
    this.servingSize,
    this.calories,
    this.isAvailable,
    this.createdAt,
  });

  DesertModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    id = docId ?? json['id'];
    name = json['name'];
    description = json['description'];
    price = json['price'];
    imageUrl = json['imageUrl'];
    prepTime = json['prepTime'];
    category = json['category'];
    servingSize = json['servingSize'];
    calories = json['calories'];
    isAvailable = json['isAvailable'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'prepTime': prepTime,
      'category': category,
      'servingSize': servingSize,
      'calories': calories,
      'isAvailable': isAvailable,
      'createdAt': createdAt,
    };
  }
}