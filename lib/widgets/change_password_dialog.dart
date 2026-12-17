import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/validators.dart';
import 'auth_widgets.dart';

/// Asks for the current password and a new one. Returns true if changed.
Future<bool?> showChangePasswordDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (_) => const _ChangePasswordDialog(),
  );
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // Checks the current password before saving the new one (AuthProvider does the hashing).
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final error = context.read<AuthProvider>().changePassword(
      current: _current.text,
      newPassword: _new.text,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    // Returns true so the caller can show the "Password updated" message.
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change password'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AuthField(
                label: 'Current password:',
                controller: _current,
                isPassword: true,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Please enter your current password.'
                    : null,
              ),
              const SizedBox(height: 12),
              AuthField(
                label: 'New password:',
                controller: _new,
                isPassword: true,
                textInputAction: TextInputAction.next,
                validator: validatePassword,
              ),
              const SizedBox(height: 12),
              AuthField(
                label: 'Confirm new password:',
                controller: _confirm,
                isPassword: true,
                textInputAction: TextInputAction.done,
                onSubmitted: _submit,
                validator: (v) =>
                    v != _new.text ? 'Passwords do not match.' : null,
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
        FilledButton(onPressed: _submit, child: const Text('Update')),
      ],
    );
  }
}
