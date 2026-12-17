import 'dart:typed_data';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/milestones.dart';
import '../utils/progress_stats.dart';
import '../utils/routes.dart';
import '../utils/snack.dart';
import '../widgets/activity_heatmap.dart';
import '../widgets/change_password_dialog.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/entrance_stagger.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final list = parts.toList();
    final first = list.first[0];
    final second = list.length > 1 ? list[1][0] : '';
    return (first + second).toUpperCase();
  }

  // Grab the messenger BEFORE the await: the context may be unusable afterwards.
  Future<void> _copyEmail(BuildContext context, String email) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: email));
    showAppSnack(messenger, 'Email copied!');
  }

  Future<void> _changePassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final changed = await showChangePasswordDialog(context);
    if (changed == true) showAppSnack(messenger, 'Password changed.');
  }

  // Asks for confirmation first, because logging out is easy to hit by accident.
  Future<void> _logOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will need to log in again to open your planner.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Log Out',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    context.read<AuthProvider>().logOut();
    // Replace everything with the Login page so Back cannot return here.
    Navigator.of(context)
        .pushAndRemoveUntil(fadeRoute(const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    // watch: editing the profile (name, school, photo) rebuilds this screen instantly.
    final user = context.watch<AuthProvider>().currentUser;
    // All the KPIs, the heatmap and the milestones are computed from the task list, so they need no storage of their own.
    final tasks = context.watch<TaskProvider>().allTasks;
    final now = DateTime.now();

    final done = tasks.where((t) => t.done).length;
    final rate = tasks.isEmpty ? 0 : (done * 100 / tasks.length).round();
    final streak = currentStreak(tasks, now);
    final milestones = computeMilestones(tasks);
    final earned = milestones.where((m) => m.earned).length;

    final name = user?.name ?? 'Guest';
    final email = user?.email ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 140),
      child: EntranceStagger(
        count: 6,
        builder: (context, reveal) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            reveal(
              0,
              _Header(
                name: name,
                email: email,
                initials: _initials(name),
                photo: user?.photoBytes,
                school: user?.school ?? '',
                course: user?.course ?? '',
                onEdit: user == null
                    ? null
                    : () => showEditProfileSheet(context),
                onCopyEmail: email.isEmpty
                    ? null
                    : () => _copyEmail(context, email),
              ),
            ),
            const SizedBox(height: 20),
            reveal(
              1,
              _Pad(
                child: Row(
                  children: [
                    Expanded(
                      child: _Kpi(
                        icon: Icons.check_circle_outline,
                        value: done,
                        label: 'Tasks done',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Kpi(
                        icon: Icons.local_fire_department_outlined,
                        value: streak,
                        label: 'Day streak',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Kpi(
                        icon: Icons.donut_large_outlined,
                        value: rate,
                        suffix: '%',
                        label: 'Completion',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            reveal(
              2,
              _Pad(
                child: _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Study Activity',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Finished tasks over the last 12 weeks',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      ActivityHeatmap(doneByDay: doneByDay(tasks)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            reveal(
              3,
              _Pad(
                child: _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Milestones',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            '$earned of ${milestones.length} earned',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final m in milestones)
                            _MilestoneChip(
                              milestone: m,
                              onTap: () => _showMilestone(context, m),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            reveal(
              4,
              _Pad(
                child: _Card(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      if (user != null) ...[
                        _MenuRow(
                          icon: Icons.person_outline,
                          label: 'Edit profile',
                          onTap: () => showEditProfileSheet(context),
                        ),
                        const Divider(height: 1, indent: 56),
                        _MenuRow(
                          icon: Icons.lock_outline,
                          label: 'Change password',
                          onTap: () => _changePassword(context),
                        ),
                        const Divider(height: 1, indent: 56),
                      ],
                      _MenuRow(
                        icon: Icons.info_outline,
                        label: 'About Study Planner',
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'Study Planner',
                          applicationVersion: '1.0.0',
                          children: const [
                            Text(
                              'A school project for PC16 Mobile Development. '
                              'Your account and settings stay on this device.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // The Log Out button is always shown.
            reveal(
              5,
              _Pad(
                child: OutlinedButton.icon(
                  onPressed: () => _logOut(context),
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    'Log Out',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    backgroundColor: Colors.white.withValues(alpha: 0.6),
                    side: BorderSide(
                      color: AppColors.danger.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tap on a milestone: a small sheet with what it is and how far you are.
  void _showMilestone(BuildContext context, Milestone m) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: m.earned ? AppColors.forest : Colors.black12,
              child: Icon(
                m.icon,
                size: 32,
                color: m.earned ? Colors.white : Colors.black45,
              ),
            ),
            const SizedBox(height: 12),
            Text(m.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(m.description, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (m.current / m.target).clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: AppColors.progressTrack,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              m.earned ? 'Earned! ${m.progressText}' : m.progressText,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

// Horizontal padding wrapper so the green header can span the full width.
class _Pad extends StatelessWidget {
  final Widget child;
  const _Pad({required this.child});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: child,
  );
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.taskCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

// Green curved header with the avatar, name and email.
class _Header extends StatelessWidget {
  final String name;
  final String email;
  final String initials;
  final Uint8List? photo;
  final String school;
  final String course;
  final VoidCallback? onEdit;
  final VoidCallback? onCopyEmail;
  const _Header({
    required this.name,
    required this.email,
    required this.initials,
    required this.photo,
    required this.school,
    required this.course,
    required this.onEdit,
    required this.onCopyEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
        boxShadow: [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'My Profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (onEdit != null)
                    Tooltip(
                      message: 'Edit profile',
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onEdit,
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: AppColors.forest,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              // Tap the avatar to change the photo (opens the edit sheet).
              ProfileAvatar(
                radius: 44,
                initials: initials,
                photo: photo,
                onTap: onEdit,
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (email.isNotEmpty)
                // Tap the email to copy it.
                Tooltip(
                  message: 'Copy email',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onCopyEmail,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              email,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              // School and course, or a hint to add them.
              if (school.isNotEmpty || course.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (school.isNotEmpty)
                        _InfoPill(icon: Icons.school_outlined, text: school),
                      if (course.isNotEmpty)
                        _InfoPill(icon: Icons.menu_book_outlined, text: course),
                    ],
                  ),
                )
              else if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.add, size: 16, color: Colors.white70),
                  label: const Text(
                    'Add your school and course',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Small rounded pill used for the school and course in the header.
class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white70),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

// A number that counts up from 0 when the screen opens.
class _Kpi extends StatelessWidget {
  final IconData icon;
  final int value;
  final String suffix;
  final String label;
  const _Kpi({
    required this.icon,
    required this.value,
    required this.label,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.progressCard,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.forest, size: 22),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(
              '${v.round()}$suffix',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.forest,
              ),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _MilestoneChip extends StatelessWidget {
  final Milestone milestone;
  final VoidCallback onTap;
  const _MilestoneChip({required this.milestone, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final earned = milestone.earned;
    return Semantics(
      button: true,
      label: '${milestone.title}, ${earned ? 'earned' : 'locked'}',
      child: Material(
        // Earned = green, locked = grey.
        color: earned ? AppColors.forest : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  earned ? milestone.icon : Icons.lock_outline,
                  size: 16,
                  color: earned ? Colors.white : Colors.black45,
                ),
                const SizedBox(width: 6),
                Text(
                  milestone.title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: earned ? Colors.white : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// A tappable row (icon, label, chevron) used for Edit profile, Change password and About.
class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.forest),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.titleGreen,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black38),
          ],
        ),
      ),
    );
  }
}
