class UserModel {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? avatar;
  final String language;
  final String? region;
  final bool isPremium;
  final DateTime? premiumExpiresAt;

  const UserModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.avatar,
    required this.language,
    this.region,
    required this.isPremium,
    this.premiumExpiresAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? '',
      phone: json['phone'],
      email: json['email'],
      avatar: json['avatar'],
      language: json['language'] ?? 'uz',
      region: json['region'],
      isPremium: json['is_premium'] ?? false,
      premiumExpiresAt: json['premium_expires_at'] != null
          ? DateTime.tryParse(json['premium_expires_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'avatar': avatar,
    'language': language,
    'region': region,
    'is_premium': isPremium,
    'premium_expires_at': premiumExpiresAt?.toIso8601String(),
  };

  UserModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? avatar,
    String? language,
    String? region,
    bool? isPremium,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      language: language ?? this.language,
      region: region ?? this.region,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiresAt: premiumExpiresAt,
    );
  }
}
