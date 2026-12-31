import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../data/models/user_profile.dart';

/// Round profile picture: gallery photo if set, otherwise initials on a colour.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.profile, this.radius = 24});

  final UserProfile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final path = profile.avatarPath;

    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Container(
          color: profile.avatarColor,
          child: path == null
              ? _fallback()
              : Image.file(
                  File(path),
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _fallback(),
                ),
        ),
      ),
    );
  }

  Widget _fallback() {
    final initials = profile.initials;
    return Center(
      child: initials.isEmpty
          ? Icon(Icons.person_rounded, color: Colors.white, size: radius)
          : Text(
              initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: radius * 0.75,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}
