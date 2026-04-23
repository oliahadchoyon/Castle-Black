class UserProfile {
  final String id;
  final String email;
  final DateTime createdAt;
  final String name;
  final String profession;
  final String phone;
  final String address;
  final String bio;
  final String? profilePicBase64;

  UserProfile({
    required this.id,
    required this.email,
    required this.createdAt,
    this.name = '',
    this.profession = '',
    this.phone = '',
    this.address = '',
    this.bio = '',
    this.profilePicBase64,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'createdAt': createdAt.toIso8601String(),
      'name': name,
      'profession': profession,
      'phone': phone,
      'address': address,
      'bio': bio,
      'profilePicBase64': profilePicBase64,
    };
  }

  factory UserProfile.fromMap(Map<dynamic, dynamic> map) {
    return UserProfile(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      name: map['name'] ?? '',
      profession: map['profession'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      bio: map['bio'] ?? '',
      profilePicBase64: map['profilePicBase64'],
    );
  }

  UserProfile copyWith({
    String? name,
    String? profession,
    String? phone,
    String? address,
    String? bio,
    String? profilePicBase64,
  }) {
    return UserProfile(
      id: id,
      email: email,
      createdAt: createdAt,
      name: name ?? this.name,
      profession: profession ?? this.profession,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      bio: bio ?? this.bio,
      profilePicBase64: profilePicBase64 ?? this.profilePicBase64,
    );
  }
}
