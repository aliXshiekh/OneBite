enum UserRole { customer, rider, admin, superAdmin }

class AppUser {
  const AppUser({
    required this.uid,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.photoUrl = '',
    this.role = UserRole.customer,
    this.restaurantId,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String photoUrl;
  final UserRole role;

  /// Set for staff (admin/rider): the restaurant they belong to.
  final String? restaurantId;

  bool get isStaff => role == UserRole.admin || role == UserRole.rider;

  static UserRole parseRole(String? s) => switch (s) {
        'rider' => UserRole.rider,
        'admin' => UserRole.admin,
        'superAdmin' => UserRole.superAdmin,
        _ => UserRole.customer,
      };

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        name: (m['name'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        phone: (m['phone'] ?? '') as String,
        address: (m['address'] ?? '') as String,
        photoUrl: (m['photoUrl'] ?? '') as String,
        role: parseRole(m['role'] as String?),
        restaurantId: m['restaurantId'] as String?,
      );

  AppUser copyWith({String? name, String? phone, String? address, String? photoUrl}) =>
      AppUser(
        uid: uid,
        email: email,
        role: role,
        restaurantId: restaurantId,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        photoUrl: photoUrl ?? this.photoUrl,
      );
}
