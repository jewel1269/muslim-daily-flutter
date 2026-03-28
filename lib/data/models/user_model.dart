class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final int prayerStreak;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.prayerStreak = 0,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      prayerStreak: map['prayerStreak'] ?? 0,
      createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
        'prayerStreak': prayerStreak,
        'createdAt': createdAt,
      };

  UserModel copyWith({
    String? name,
    String? email,
    String? photoUrl,
    int? prayerStreak,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      prayerStreak: prayerStreak ?? this.prayerStreak,
      createdAt: createdAt,
    );
  }
}
