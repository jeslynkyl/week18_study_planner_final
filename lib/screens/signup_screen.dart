import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/entrance_stagger.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // One key for the whole form: validate() runs every field's validator at once.
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // Validates first, then creates the account. Sign Up never logs in by itself;
  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    final email = _email.text.trim();
    final error = context.read<AuthProvider>().signUp(
      name: _name.text,
      email: email,
      password: _password.text,
    );
    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop(email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.forest,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: EntranceStagger(
                  count: 8,
                  builder: (context, reveal) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      reveal(
                        0,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: const Text(
                            'Sign Up',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: AppColors.forest,
                            ),
                          ),
                        ),
                      ),
                      reveal(
                        1,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AuthField(
                            label: 'Full name:',
                            controller: _name,
                            maxLength: 40,
                            textInputAction: TextInputAction.next,
                            validator: (v) {
                              final t = v?.trim() ?? '';
                              if (t.isEmpty) return 'Please enter your name.';
                              if (t.length < 2) return 'Name is too short.';
                              return null;
                            },
                          ),
                        ),
                      ),
                      reveal(
                        2,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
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
                        3,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AuthField(
                            label: 'Password:',
                            controller: _password,
                            isPassword: true,
                            validator: validatePassword,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ),
                      reveal(
                        4,
                        Padding(
                          padding: const EdgeInsets.only(bottom: 28),
                          child: AuthField(
                            label: 'Confirm password:',
                            controller: _confirm,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            onSubmitted: _submit,
                            // Confirm field: only valid when it matches the password above.
                            validator: (v) => v != _password.text
                                ? 'Passwords do not match.'
                                : null,
                          ),
                        ),
                      ),
                      reveal(
                        5,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AuthButton(
                              label: 'Create Account',
                              loading: _loading,
                              onPressed: _submit,
                            ),
                            AuthError(message: _error),
                          ],
                        ),
                      ),
                      reveal(
                        6,
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Already have an account?',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black54,
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text(
                                  'Login',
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
                      reveal(
                        7,
                        const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: TermsText(),
                        ),
                      ),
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
