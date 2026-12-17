import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/validators.dart';
import 'auth_widgets.dart';

/// Offline password reset. Returns true when the password was changed.
Future<bool?> showForgotPasswordDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (_) => const _ForgotPasswordDialog(),
  );
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog();

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Demo-only reset: sets a new password for an account that exists on this device.
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final error = context.read<AuthProvider>().resetPassword(
      email: _email.text,
      newPassword: _password.text,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    // Returns true so Login can tell the user the password was updated.
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset password'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Accounts are saved on this device only, so there is no email '
                'link. Enter your email and choose a new password.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              AuthField(
                label: 'Email:',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              AuthField(
                label: 'New password:',
                controller: _password,
                isPassword: true,
                validator: validatePassword,
                textInputAction: TextInputAction.done,
                onSubmitted: _submit,
              ),
              AuthError(message: _error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Reset')),
      ],
    );
  }
}
