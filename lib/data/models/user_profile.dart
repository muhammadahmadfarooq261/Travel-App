import 'dart:ui' show Color;

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.reviews,
    this.phone = '',
    this.location = '',
    this.dateOfBirth,
    this.avatarPath,
    this.avatarColor = const Color(0xFFFF6B4A),
  });

  final String name;
  final String email;
  final int reviews;
  final String phone;
  final String location;
  final DateTime? dateOfBirth;

  /// Path of the photo picked from the gallery (null = no photo).
  final String? avatarPath;

  /// Background colour used when there is no photo.
  final Color avatarColor;

  String get firstName => name.trim().split(' ').first;

  String get initials => name
      .trim()
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join()
      .toUpperCase();

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? location,
    DateTime? dateOfBirth,
    String? avatarPath,
    bool clearAvatar = false,
    Color? avatarColor,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      reviews: reviews,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      avatarColor: avatarColor ?? this.avatarColor,
    );
  }
}
