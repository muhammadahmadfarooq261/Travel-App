class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[\w.+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$');

  static String? name(String? v, {String label = 'Name'}) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return '$label is required';
    if (t.length < 2) return '$label is too short';
    return null;
  }

  static String? email(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Email is required';
    if (!_email.hasMatch(t)) return 'Enter a valid email address';
    return null;
  }

  /// Login: only checks it is not empty.
  static String? passwordRequired(String? v) =>
      (v == null || v.isEmpty) ? 'Password is required' : null;

  /// Register / reset: at least 8 chars, with a letter and a number.
  static String? newPassword(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return 'Password is required';
    if (t.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(t) || !RegExp(r'\d').hasMatch(t)) {
      return 'Use letters and numbers';
    }
    return null;
  }

  /// 0 (empty) .. 4 (strong)
  static int strength(String v) {
    if (v.isEmpty) return 0;
    var s = 0;
    if (v.length >= 8) s++;
    if (RegExp(r'[a-z]').hasMatch(v) && RegExp(r'[A-Z]').hasMatch(v)) s++;
    if (RegExp(r'\d').hasMatch(v)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(v) || v.length >= 12) s++;
    return s == 0 ? 1 : s;
  }
}
