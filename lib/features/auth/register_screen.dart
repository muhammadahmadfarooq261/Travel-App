import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/auth_controller.dart';
import '../../core/utils/validators.dart';
import 'widgets/auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _agree = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      setState(() => _error = 'Please accept the Terms and Privacy Policy to continue.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await AuthController.instance.register(
      firstName: _first.text,
      lastName: _last.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;

    if (result.success) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AuthController.instance.routeAfterAuth, (_) => false);
    } else {
      setState(() {
        _loading = false;
        _error = result.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      title: 'Create Your Account',
      subtitle: 'Sign up to book stays, save favorites\nand plan trips in one place.',
      footer: AuthSwitchLine(
        text: 'Already have an account? ',
        action: 'Log In',
        onTap: _loading ? null : () => Navigator.pop(context),
      ),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AuthField(
                      label: 'First Name',
                      hint: 'Ali',
                      controller: _first,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.givenName],
                      validator: (v) => Validators.name(v, label: 'First name'),
                      enabled: !_loading,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AuthField(
                      label: 'Last Name',
                      hint: 'Khan',
                      controller: _last,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.familyName],
                      validator: (v) => Validators.name(v, label: 'Last name'),
                      enabled: !_loading,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AuthField(
                label: 'Email',
                hint: 'example@gmail.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
                enabled: !_loading,
              ),
              const SizedBox(height: 18),
              AuthField(
                label: 'Password',
                hint: 'At least 8 characters',
                controller: _password,
                obscure: true,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.newPassword,
                onChanged: (_) => setState(() {}),
                enabled: !_loading,
              ),
              PasswordStrengthBar(password: _password.text),
              const SizedBox(height: 18),
              AuthField(
                label: 'Confirm Password',
                hint: 'Re-enter your password',
                controller: _confirm,
                obscure: true,
                textInputAction: TextInputAction.done,
                validator: (v) => v != _password.text ? 'Passwords do not match' : null,
                enabled: !_loading,
                onSubmitted: _submit,
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _agree,
                      activeColor: AppColors.primary,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onChanged: _loading ? null : (v) => setState(() => _agree = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      children: [
                        const Text('I agree to the Terms and ',
                            style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, AppRoutes.privacy),
                          child: const Text(
                            'Privacy Policy',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AuthErrorBanner(message: _error),
              AuthButton(
                label: 'Register',
                icon: Icons.person_add_alt_1_rounded,
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 26),
              const SocialSignInRow(),
            ],
          ),
        ),
      ),
    );
  }
}
