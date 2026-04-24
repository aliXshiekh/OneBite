class DealsModel{
  final String? id;
  final String title;
  final String subtitle;
  final String description;
  final String? imageUrl;
  final String discount;
  final DateTime createdAt;
  final bool isActive;
  String? price;

  DealsModel({this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
    required this.discount,
    required this.createdAt,
    this.isActive=true,
    this.price,
  });

  Map<String,dynamic>toMap(){
    return{
      'title':title,
      'subtitle':subtitle,
      'description':description,
      'imageUrl':imageUrl,
      'discount':discount,
      'createdAt':createdAt.toIso8601String(),
      'isActive':isActive,
      'price':price,
    };
  }

  factory DealsModel.fromMap(Map<String,dynamic>map,String id){
    return DealsModel(
        id: id,
        title: map['title'],
        subtitle: map['subtitle'],
        description:map ['description'],
        imageUrl: map['imageUrl'],
        discount: map['discount'],
        createdAt: DateTime.parse(map['createdAt']),
        price: map['price'],
    );
  }


}