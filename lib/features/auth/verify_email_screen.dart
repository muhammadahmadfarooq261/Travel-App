import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/auth_controller.dart';
import 'widgets/auth_widgets.dart';

/// Shown after Register (or Login with an unverified email).
/// Checks automatically every few seconds, so as soon as the user taps the
/// link in the email the app moves on to Home.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> with WidgetsBindingObserver {
  static const _cooldownSeconds = 60;

  Timer? _poll;
  Timer? _tick;
  int _cooldown = _cooldownSeconds; // a mail was just sent
  bool _checking = false;
  bool _resending = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCooldown();
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => _check(silent: true));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  // When the user comes back from the mail app, check right away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check(silent: true);
  }

  void _startCooldown() {
    _tick?.cancel();
    setState(() => _cooldown = _cooldownSeconds);
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_cooldown <= 1) {
        t.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  Future<void> _check({bool silent = false}) async {
    if (_checking) return;
    if (!silent) {
      setState(() {
        _checking = true;
        _error = null;
        _info = null;
      });
    } else {
      _checking = true;
    }
    final ok = await AuthController.instance.checkVerified();
    if (!mounted) return;
    _checking = false;
    if (ok) {
      _poll?.cancel();
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.main, (_) => false);
      return;
    }
    if (!silent) {
      setState(() => _error = 'Your email is not verified yet. Open the link in the email first.');
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
      _info = null;
    });
    final r = await AuthController.instance.resendVerification();
    if (!mounted) return;
    setState(() {
      _resending = false;
      _error = r.error;
      _info = r.success ? 'Verification email sent again. Check your inbox and Spam.' : null;
    });
    if (r.success) _startCooldown();
  }

  Future<void> _logout() async {
    await AuthController.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthController.instance.currentEmail;

    return PopScope(
      canPop: false,
      child: AuthScaffold(
        title: 'Verify Your Email',
        subtitle: 'We sent a verification link to\n$email\nOpen it, then come back to the app.',
        footer: AuthSwitchLine(
          text: 'Wrong email? ',
          action: 'Log out',
          onTap: _logout,
        ),
        child: Column(
          children: [
            const Icon(Icons.mark_email_unread_rounded, color: AppColors.primary, size: 76),
            const SizedBox(height: 14),
            const Text(
              'Tip: if you do not see it, check the Spam or Junk folder.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 24),
            AuthErrorBanner(message: _error),
            if (_info != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F6EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_info!,
                    style: const TextStyle(color: AppColors.success, fontSize: 13)),
              ),
            AuthButton(
              label: "I've Verified My Email",
              icon: Icons.verified_rounded,
              loading: _checking,
              onPressed: _check,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton(
                onPressed: (_cooldown > 0 || _resending) ? null : _resend,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0x1F000000)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                child: Text(
                  _resending
                      ? 'Sending...'
                      : _cooldown > 0
                          ? 'Resend email in ${_cooldown}s'
                          : 'Resend Email',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
