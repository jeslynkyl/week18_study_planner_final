import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Pieces shared by the Login and Sign Up screens, so both look identical.
const _fieldFill = Color(0xFFEDEDED);

/// A small grey label above a light grey box, like the design reference.
class AuthField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool isPassword;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;
  final int? maxLength;

  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.isPassword = false,
    this.textInputAction,
    this.onSubmitted,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 6),
        _FieldBox(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          isPassword: isPassword,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          maxLength: maxLength,
        ),
      ],
    );
  }
}

class _FieldBox extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool isPassword;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;
  final int? maxLength;

  const _FieldBox({
    required this.controller,
    required this.validator,
    required this.keyboardType,
    required this.isPassword,
    required this.textInputAction,
    required this.onSubmitted,
    required this.maxLength,
  });

  @override
  State<_FieldBox> createState() => _FieldBoxState();
}

class _FieldBoxState extends State<_FieldBox> {
  // Passwords start hidden; the eye icon toggles them.
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      maxLength: widget.maxLength,
      obscureText: widget.isPassword && _hidden,
      enableSuggestions: !widget.isPassword,
      autocorrect: !widget.isPassword,
      decoration: InputDecoration(
        counterText: '', // hide the "0/40" counter, keep the limit
        filled: true,
        fillColor: _fieldFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: AppColors.forest, width: 1.5),
        ),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: _hidden ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: Icon(
                  _hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: Colors.black45,
                ),
              )
            : null,
      ),
    );
  }
}

/// The wide green button ("Login", "Create Account").
class AuthButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  /// While true the label morphs into a small spinner and taps are ignored.
  final bool loading;
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.forest,
        disabledBackgroundColor: AppColors.forest,
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      // Cross-fade between the label and the spinner.
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: loading
            ? const SizedBox(
                key: ValueKey('spinner'),
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                key: const ValueKey('label'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

/// Red message shown under the form when log in / sign up fails.
class AuthError extends StatelessWidget {
  final String? message;
  const AuthError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message!,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.danger,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// "By creating or logging into an account you are agreeing with our
/// Terms and Conditions and Privacy Statement" with tappable links.
class TermsText extends StatelessWidget {
  const TermsText({super.key});

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: Colors.black54,
    );
    const link = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      color: AppColors.forest,
    );
    return Column(
      children: [
        const Text(
          'By creating or logging into an account you are agreeing with our',
          textAlign: TextAlign.center,
          style: small,
        ),
        // Wrap (not Row) so the links drop to the next line on narrow phones instead of overflowing.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _LinkText(
              'Terms and Conditions',
              link,
              () => _showInfo(
                context,
                'Terms and Conditions',
                'Study Planner is a school project. Use it to plan your '
                    'own study tasks. Your tasks and account stay on this '
                    'device only and are not shared with anyone.',
              ),
            ),
            const Text(' and ', style: small),
            _LinkText(
              'Privacy Statement',
              link,
              () => _showInfo(
                context,
                'Privacy Statement',
                'We store your name, email and a scrambled (hashed) copy of '
                    'your password on this device only. Nothing is uploaded '
                    'to a server. Clearing the browser or app data removes '
                    'your account.',
              ),
            ),
          ],
        ),
      ],
    );
  }

  static void _showInfo(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _LinkText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final VoidCallback onTap;
  const _LinkText(this.text, this.style, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(text, style: style),
      ),
    );
  }
}
