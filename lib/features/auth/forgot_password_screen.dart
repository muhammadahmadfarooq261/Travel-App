import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/state/auth_controller.dart';
import '../../core/utils/validators.dart';
import 'widgets/auth_widgets.dart';

/// Sends a real password-reset link to the user's email (Firebase).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email = TextEditingController(text: widget.initialEmail);

  bool _loading = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await AuthController.instance.sendPasswordReset(_email.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.error;
      _sent = result.success;
    });
  }
  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return AuthScaffold(
        showBack: true,
        title: 'Check Your Email',
        subtitle: 'If an account exists for\n${_email.text.trim()}\nwe sent a link to reset the password.\nCheck Spam/Junk too.',
        child: Column(
          children: [
            const SizedBox(height: 8),
            const Icon(Icons.mark_email_read_rounded, color: AppColors.success, size: 72),
            const SizedBox(height: 28),
            AuthButton(label: 'Back to Log In', onPressed: () => Navigator.pop(context)),
          ],
        ),
      );
    }

    return AuthScaffold(
      showBack: true,
      title: 'Forgot Password?',
      subtitle: "Enter your account email and we'll send\nyou a link to reset your password.",
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuthField(
              label: 'Email',
              hint: 'example@gmail.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: Validators.email,
              enabled: !_loading,
              onSubmitted: _submit,
            ),
            const SizedBox(height: 24),
            AuthErrorBanner(message: _error),
            AuthButton(
              label: 'Send Reset Link',
              icon: Icons.send_rounded,
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
