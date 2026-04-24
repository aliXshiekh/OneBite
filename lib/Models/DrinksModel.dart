class DrinksModel {
  String? id;
  String? name;
  String? price;
  String? image;
  String? category;
  bool? available;

  DrinksModel({
    this.id,
    this.name,
    this.price,
    this.image,
    this.category,
    this.available,
  });

  // Json to dart
  DrinksModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'];
    image = json['image'];
    category = json['category'];
    available = json['available'];
  }

  // Dart to json
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image': image,
      'category': category,
      'available': available,
    };
  }
}