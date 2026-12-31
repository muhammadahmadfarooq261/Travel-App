import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/auth_controller.dart';
import '../../core/utils/validators.dart';
import 'widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: AuthController.instance.rememberedEmail);
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  late bool _remember = AuthController.instance.rememberedEmail.isNotEmpty;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await AuthController.instance.login(
      email: _email.text,
      password: _password.text,
      remember: _remember,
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
      title: 'Welcome Back',
      subtitle: 'Log in to continue planning your next trip\nand manage your bookings.',
      footer: AuthSwitchLine(
        text: "Don't have an account? ",
        action: 'Register',
        onTap: _loading ? null : () => Navigator.pushNamed(context, AppRoutes.register),
      ),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthField(
                label: 'Email',
                hint: 'example@gmail.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
                enabled: !_loading,
                onSubmitted: () => _passwordFocus.requestFocus(),
              ),
              const SizedBox(height: 18),
              AuthField(
                label: 'Password',
                hint: 'Enter your password',
                controller: _password,
                focusNode: _passwordFocus,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: Validators.passwordRequired,
                enabled: !_loading,
                onSubmitted: _submit,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: _loading ? null : () => setState(() => _remember = !_remember),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _remember,
                            activeColor: AppColors.primary,
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            onChanged: _loading ? null : (v) => setState(() => _remember = v ?? false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Remember me',
                            style: TextStyle(fontSize: 13, color: AppColors.textGrey)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _loading
                        ? null
                        : () => Navigator.pushNamed(context, AppRoutes.forgotPassword,
                            arguments: _email.text.trim()),
                    child: const Text('Forgot Password?',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy)),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              AuthErrorBanner(message: _error),
              AuthButton(label: 'Log In', icon: Icons.login_rounded, loading: _loading, onPressed: _submit),
              const SizedBox(height: 26),
              const SocialSignInRow(),
            ],
          ),
        ),
      ),
    );
  }
}
