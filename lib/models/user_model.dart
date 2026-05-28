class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // 'user' or 'admin'
  final String photoUrl;
  final String memberType; // 'Cliente frecuente', etc.
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.role = 'user',
    this.photoUrl = '',
    this.memberType = 'Cliente nuevo',
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'user',
      photoUrl: map['photoUrl'] ?? '',
      memberType: map['memberType'] ?? 'Cliente nuevo',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'photoUrl': photoUrl,
      'memberType': memberType,
      'createdAt': createdAt,
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? photoUrl,
    String? memberType,
    String? role,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      memberType: memberType ?? this.memberType,
      createdAt: createdAt,
    );
  }
}