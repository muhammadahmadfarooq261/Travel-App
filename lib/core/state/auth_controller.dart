import 'dart:convert';
import 'dart:ui' show Color;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/user_profile.dart';
import '../routes/app_routes.dart';
import 'bookings_controller.dart';
import 'favorites_controller.dart';
import 'nav_controller.dart';
import 'profile_controller.dart';

/// Result of a login / register / reset call. [error] is null on success.
class AuthResult {
  const AuthResult.ok()
      : error = null,
        cancelled = false;
  const AuthResult.fail(this.error) : cancelled = false;

  /// The user closed the Google window. Not an error, nothing to show.
  const AuthResult.cancelled()
      : error = null,
        cancelled = true;

  final String? error;
  final bool cancelled;
  bool get success => error == null && !cancelled;
}

/// Firebase Authentication (email + password).
///
/// Accounts live on Firebase's servers, so they work on any phone and the
/// password is never stored in the app. Profile extras (phone, photo path...)
/// are kept on the device per user id.
class AuthController extends ChangeNotifier {
  AuthController._();

  static final AuthController instance = AuthController._();

  static const _kOnboarded = 'auth_onboarded';
  static const _kRemember = 'auth_remember_email';
  static const _kProfilePrefix = 'profile_';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  late SharedPreferences _prefs;
  bool _onboarded = false;
  String _rememberedEmail = '';
  bool _loading = false;

  bool get isLoggedIn => _auth.currentUser != null;
  String get rememberedEmail => _rememberedEmail;
  String get currentEmail => _auth.currentUser?.email ?? '';

  /// Signed in, but the email link has not been tapped yet.
  bool get needsVerification {
    final u = _auth.currentUser;
    return u != null && !u.emailVerified;
  }

  /// Where to go right after a successful login / register.
  String get routeAfterAuth => needsVerification ? AppRoutes.verifyEmail : AppRoutes.main;

  /// First screen of the app.
  String get startRoute {
    if (isLoggedIn) return routeAfterAuth;
    return _onboarded ? AppRoutes.login : AppRoutes.onboarding;
  }

  /// Call once from main() after Firebase.initializeApp().
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _onboarded = _prefs.getBool(_kOnboarded) ?? false;
    _rememberedEmail = _prefs.getString(_kRemember) ?? '';

    final user = _auth.currentUser;
    if (user != null) _loadProfile(user);

    // Save profile edits (name, photo...) for the logged-in user.
    ProfileController.instance.addListener(_persistProfile);
  }

  Future<void> markOnboardingSeen() async {
    _onboarded = true;
    await _prefs.setBool(_kOnboarded, true);
  }

  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      final name = '${firstName.trim()} ${lastName.trim()}'.trim();
      await user.updateDisplayName(name);
      // Firebase emails a verification link to the user.
      await user.sendEmailVerification();
      await _prefs.setString(
        '$_kProfilePrefix${user.uid}',
        jsonEncode({'name': name, 'email': email.trim()}),
      );
      _loadProfile(user, fallbackName: name);
      notifyListeners();
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_message(e.code));
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Check your internet and try again.');
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
    required bool remember,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _rememberedEmail = remember ? email.trim() : '';
      await _prefs.setString(_kRemember, _rememberedEmail);
      _loadProfile(cred.user!);
      notifyListeners();
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_message(e.code));
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Check your internet and try again.');
    }
  }

  bool _googleReady = false;

  /// Sign in (or sign up) with a Google account. Google accounts come with a
  /// verified email, so no verification mail is needed.
  Future<AuthResult> signInWithGoogle() async {
    try {
      if (!_googleReady) {
        await GoogleSignIn.instance.initialize();
        _googleReady = true;
      }
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        return const AuthResult.fail('Google did not return a login token. Please try again.');
      }
      final cred = await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      _loadProfile(cred.user!);
      notifyListeners();
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_message(e.code));
    } on GoogleSignInException catch (e) {
      final text = e.toString().toLowerCase();
      if (text.contains('cancel') || text.contains('interrupt')) {
        return const AuthResult.cancelled();
      }
      return AuthResult.fail('Google sign-in failed. Check SHA-1 and google-services.json setup. ($e)');
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Check your internet and try again.');
    }
  }

  /// Sends the verification email again.
  Future<AuthResult> resendVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_message(e.code));
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Check your internet and try again.');
    }
  }

  /// Re-reads the account from Firebase. True once the link has been tapped.
  Future<bool> checkVerified() async {
    try {
      await _auth.currentUser?.reload();
    } catch (_) {
      return false;
    }
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return false;
    _loadProfile(user);
    notifyListeners();
    return true;
  }

  /// Sends a real password-reset link to the user's email.
  Future<AuthResult> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.fail(_message(e.code));
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Check your internet and try again.');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    // Clear the previous user's in-memory data so the next user starts clean.
    FavoritesController.instance.clear();
    for (final b in List.of(BookingsController.instance.bookings)) {
      BookingsController.instance.remove(b.id);
    }
    NavController.reset();
    notifyListeners();
  }

  // ---------- internals ----------

  static String _message(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Incorrect email or password.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Please log in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters with letters and numbers.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email. Log in with your password instead.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'operation-not-allowed':
        return 'Email login is not enabled in Firebase yet (Authentication > Sign-in method).';
      default:
        return 'Something went wrong ($code). Please try again.';
    }
  }

  void _loadProfile(User user, {String? fallbackName}) {
    Map<String, dynamic> p = {};
    final raw = _prefs.getString('$_kProfilePrefix${user.uid}');
    if (raw != null) {
      try {
        p = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {}
    }
    final dob = p['dob'] as String?;
    final displayName = (user.displayName ?? '').trim();

    _loading = true;
    ProfileController.instance.update(
      UserProfile(
        name: (p['name'] as String?) ??
            (displayName.isNotEmpty ? displayName : (fallbackName ?? 'Traveler')),
        email: (p['email'] as String?) ?? (user.email ?? ''),
        reviews: 0,
        phone: (p['phone'] as String?) ?? '',
        location: (p['location'] as String?) ?? '',
        dateOfBirth: dob == null ? null : DateTime.tryParse(dob),
        avatarPath: p['avatarPath'] as String?,
        avatarColor: Color((p['avatarColor'] as int?) ?? 0xFFFF6B4A),
      ),
    );
    _loading = false;
  }

  void _persistProfile() {
    final user = _auth.currentUser;
    if (_loading || user == null) return;
    final p = ProfileController.instance.profile;
    _prefs.setString(
      '$_kProfilePrefix${user.uid}',
      jsonEncode({
        'name': p.name,
        'email': p.email,
        'phone': p.phone,
        'location': p.location,
        'dob': p.dateOfBirth?.toIso8601String(),
        'avatarPath': p.avatarPath,
        // ignore: deprecated_member_use
        'avatarColor': p.avatarColor.value,
      }),
    );
  }
}
