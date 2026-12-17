import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/routes.dart';
import '../utils/snack.dart';
import '../utils/validators.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/entrance_stagger.dart';
import '../widgets/forgot_password_dialog.dart';
import 'main_shell.dart';
import 'signup_screen.dart';

/// Login page: email, password, "Remember me", "Forgot Password ?", a Login button and a link to Sign up.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  // "Remember me": if true the session is saved so the splash can skip Login next time.
  bool _remember = false;
  bool _loading = false;
  String? _error; // message from the provider, e.g. wrong password

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Validate -> spinner -> ask AuthProvider to check the credentials.
  // The provider returns an error message (or null), so this screen only shows it.
  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    // Button morphs into a spinner. The short pause is deliberate: it gives the user feedback that something is happening.
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    final error = context.read<AuthProvider>().logIn(
      email: _email.text,
      password: _password.text,
      remember: _remember,
    );
    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }
    // Success: replace the whole intro stack with the app so the back
    // button cannot return to the login form.
    Navigator.of(context)
        .pushAndRemoveUntil(fadeRoute(const MainShell()), (_) => false);
  }

  // Opens Sign Up. When it returns an email, the account was just created:
  // fill in the email and ask the user to log in with it.
  Future<void> _openSignUp() async {
    final created = await Navigator.of(context)
        .push<String>(sharedAxisRoute(const SignUpScreen()));
    if (created == null || !mounted) return;
    setState(() {
      _email.text = created;
      _password.clear();
      _error = null;
    });
    showAppSnack(
      ScaffoldMessenger.of(context),
      'Account created! Please log in.',
    );
  }

  // Offline "forgot password": there is no server to email, so the user picks a new password on this device.
  Future<void> _forgot() async {
    final messenger = ScaffoldMessenger.of(context);
    final changed = await showForgotPasswordDialog(context);
    if (changed == true) {
      showAppSnack(messenger, 'Password updated. You can log in now.');
    }
  }

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: AppColors.forest,
    );
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                // Each group fades in and rises, one after another.
                child: EntranceStagger(
                  count: 7,
                  builder: (context, reveal) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      reveal(
                        0,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 32),
                          child: Column(
                            children: [
                              // Small brand badge, so Login feels connected
                              // to the splash screen the user just saw.
                              Container(
                                width: 76,
                                height: 76,
                                padding: const EdgeInsets.all(14),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF2EFE6),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 14,
                                      offset: Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Image.asset('assets/images/logo.png'),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Login',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.forest,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      reveal(
                        1,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: AuthField(
                            label: 'Email:',
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            validator: validateEmail,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ),
                      reveal(
                        2,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AuthField(
                            label: 'Password:',
                            controller: _password,
                            isPassword: true,
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Please enter your password.'
                                : null,
                            textInputAction: TextInputAction.done,
                            onSubmitted: _submit,
                          ),
                        ),
                      ),
                      reveal(
                        3,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 28),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () =>
                                    setState(() => _remember = !_remember),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: _remember,
                                        activeColor: AppColors.forest,
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        onChanged: (v) => setState(
                                          () => _remember = v ?? false,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text('Remember me', style: small),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              InkWell(
                                onTap: _forgot,
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    'Forgot Password ?',
                                    style: small,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      reveal(
                        4,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AuthButton(
                              label: 'Login',
                              loading: _loading,
                              onPressed: _submit,
                            ),
                            AuthError(message: _error),
                          ],
                        ),
                      ),
                      reveal(
                        5,
                        Padding(
                          padding: const EdgeInsets.only(top: 20, bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Don't have an account?",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black54,
                                ),
                              ),
                              TextButton(
                                onPressed: _openSignUp,
                                child: const Text(
                                  'Sign up',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.forest,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      reveal(6, const TermsText()),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
