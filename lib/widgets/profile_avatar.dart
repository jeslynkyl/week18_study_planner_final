import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Round profile picture. Shows [photo] when there is one,
/// otherwise the user's [initials] on a cream circle. [onTap] adds a small camera badge.
class ProfileAvatar extends StatelessWidget {
  final double radius;
  final String initials;
  final Uint8List? photo;
  final VoidCallback? onTap;
  final Color ringColor;

  const ProfileAvatar({
    super.key,
    required this.radius,
    required this.initials,
    this.photo,
    this.onTap,
    this.ringColor = const Color(0x80FFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: 2),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFF2EFE6),
        // MemoryImage draws the picture from the bytes we saved.
        backgroundImage: photo == null ? null : MemoryImage(photo!),
        child: photo == null
            ? Text(
                initials,
                style: TextStyle(
                  fontSize: radius * 0.78,
                  fontWeight: FontWeight.w800,
                  color: AppColors.forest,
                ),
              )
            : null,
      ),
    );
    // Only tappable (with a camera badge) when the screen gives an onTap.
    if (onTap == null) return avatar;

    return Tooltip(
      message: 'Change photo',
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            avatar,
            Positioned(
              right: 0,
              bottom: 2,
              child: Container(
                width: radius * 0.62,
                height: radius * 0.62,
                decoration: BoxDecoration(
                  color: AppColors.forest,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(
                  Icons.photo_camera_outlined,
                  size: radius * 0.34,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
