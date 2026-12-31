import '../models/user_profile.dart';

/// Dummy user. Replace with real auth / API data later.
class UserData {
  UserData._();

  static const UserProfile current = UserProfile(
    name: 'M.Ahmad ',
    email: 'aHmadfarooq261@example.com',
    reviews: 8,
    phone: '+92 300 1234567',
    location: 'Lahore, Pakistan',
  );
}
