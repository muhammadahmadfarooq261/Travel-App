import 'package:flutter/foundation.dart';

import '../../data/models/user_profile.dart';
import '../../data/sources/user_data.dart';

/// Holds the logged-in user's profile. Screens listen to it, so any
/// change made in Edit Profile shows up everywhere instantly.
class ProfileController extends ChangeNotifier {
  ProfileController._();

  static final ProfileController instance = ProfileController._();

  UserProfile _profile = UserData.current;

  UserProfile get profile => _profile;

  void update(UserProfile profile) {
    _profile = profile;
    notifyListeners();
  }
}
