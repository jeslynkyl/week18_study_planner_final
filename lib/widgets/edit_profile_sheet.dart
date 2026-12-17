import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/photo_picker.dart';
import '../utils/snack.dart';
import 'auth_widgets.dart';
import 'profile_avatar.dart';

/// Bottom sheet to edit the profile: photo, name, school and course.
Future<void> showEditProfileSheet(BuildContext context) {
  final messenger = ScaffoldMessenger.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _EditProfileSheet(messenger: messenger),
  );
}

class _EditProfileSheet extends StatefulWidget {
  final ScaffoldMessengerState messenger;
  const _EditProfileSheet({required this.messenger});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  // A photo bigger than this (after shrinking) is refused.
  static const _maxPhotoBytes = 600 * 1024;

  final _formKey = GlobalKey<FormState>();
  // Controllers hold what the user types; they are created in initState and disposed in dispose().
  late final TextEditingController _name;
  late final TextEditingController _school;
  late final TextEditingController _course;

  // Changes are only applied when the user taps Save, so Cancel discards.
  Uint8List? _newPhoto;
  // True when the user pressed Remove: applied only when they tap Save (Cancel discards).
  bool _removePhoto = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _name = TextEditingController(text: user?.name ?? '');
    _school = TextEditingController(text: user?.school ?? '');
    _course = TextEditingController(text: user?.course ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    _course.dispose();
    super.dispose();
  }

  // Opens the gallery, rejects pictures that are too big, and only previews the choice.
  Future<void> _choosePhoto() async {
    try {
      final bytes = await pickProfilePhoto();
      if (bytes == null || !mounted) return; // cancelled
      if (bytes.length > _maxPhotoBytes) {
        setState(
          () => _error = 'That picture is too large. Try a smaller one.',
        );
        return;
      }
      setState(() {
        _newPhoto = bytes;
        _removePhoto = false;
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not open that picture.');
    }
  }

  // Nothing is written until Save: validates, then sends all changes to AuthProvider in one call.
  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final error = context.read<AuthProvider>().updateProfile(
      name: _name.text,
      school: _school.text,
      course: _course.text,
      photoBase64: _newPhoto == null ? null : base64Encode(_newPhoto!),
      clearPhoto: _removePhoto,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context);
    showAppSnack(widget.messenger, 'Profile updated.');
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final list = parts.toList();
    if (list.isEmpty) return '?';
    return (list.first[0] + (list.length > 1 ? list[1][0] : '')).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser;
    // What the preview shows: a newly chosen photo, else the saved one, unless the user chose to remove it.
    final Uint8List? shown = _removePhoto
        ? null
        : (_newPhoto ?? user?.photoBytes);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Edit profile',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              // Photo preview with camera badge, plus Choose / Remove.
              Center(
                child: ProfileAvatar(
                  radius: 48,
                  initials: _initials(_name.text),
                  photo: shown,
                  ringColor: AppColors.forest.withValues(alpha: 0.35),
                  onTap: _choosePhoto,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: _choosePhoto,
                    icon: const Icon(Icons.upload_outlined, size: 18),
                    label: const Text('Choose photo'),
                  ),
                  if (shown != null)
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _newPhoto = null;
                        _removePhoto = true;
                      }),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Remove'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              AuthField(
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
              const SizedBox(height: 14),
              AuthField(
                label: 'School name:',
                controller: _school,
                maxLength: 60,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              AuthField(
                label: 'Course / Program:',
                controller: _course,
                maxLength: 60,
                textInputAction: TextInputAction.done,
                onSubmitted: _save,
              ),
              const SizedBox(height: 4),
              const Text(
                'School and course are optional. Your email is your login, so '
                'it cannot be changed.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              AuthError(message: _error),
              const SizedBox(height: 20),
              AuthButton(label: 'Save Changes', onPressed: _save),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.forest),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
