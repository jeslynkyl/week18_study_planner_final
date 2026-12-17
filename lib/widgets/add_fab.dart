import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class AddFab extends StatefulWidget {
  final VoidCallback onPressed;
  const AddFab({super.key, required this.onPressed});

  @override
  State<AddFab> createState() => _AddFabState();
}

class _AddFabState extends State<AddFab> {
  bool _pressed = false;
  double _turns = 0;

  void _handleTap() {
    setState(() => _turns += 0.25);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    // Semantics lets screen readers announce this as "Add task, button".
    return Semantics(
      button: true,
      label: 'Add task',
      child: AnimatedScale(
        scale: _pressed ? 0.88 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Material(
          color: AppColors.forest,
          shape: const CircleBorder(),
          elevation: _pressed ? 2 : 6,
          shadowColor: Colors.black,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            splashColor: Colors.white24,
            highlightColor: Colors.white10,
            onHighlightChanged: (down) => setState(() => _pressed = down),
            onTap: _handleTap,
            child: SizedBox(
              width: 60,
              height: 60,
              child: Center(
                child: AnimatedRotation(
                  turns: _turns,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: const Icon(Icons.add, color: Colors.white, size: 34),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
