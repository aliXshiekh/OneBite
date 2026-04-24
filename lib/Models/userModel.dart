class UserModel {
  String? id;
  String? name;
  String? email;
  String? phone;
  String? address;
  String? profileImageUrl;
  List<String>? orders;
  String? createdAt;
  String? fcmToken;
  String? role; // "user" or "rider"


  UserModel(
      {this.id,
        this.name,
        this.email,
        this.phone,
        this.address,
        this.profileImageUrl,
        this.orders,
        this.createdAt,
        this.fcmToken,
        this.role = "user",
      });

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    address = json['address'];
    profileImageUrl = json['imageUrl'];
    orders = json['orders'] != null ? List<String>.from(json['orders']) : [];
    createdAt = json['createdAt'];
    fcmToken = json['fcmToken'];
    role = json['role'] ?? "user";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['address'] = this.address;
    data['imageUrl'] = this.profileImageUrl;
    data['orders'] = this.orders;
    data['createdAt'] = this.createdAt;
    data['fcmToken'] = this.fcmToken;
    data['role'] = this.role;
    return data;
  }
}