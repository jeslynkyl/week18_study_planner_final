import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class BottomNavPill extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int> onTap;
  const BottomNavPill({
    super.key,
    required this.activeIndex,
    required this.onTap,
  });

  // All four icons are from the same "outlined" family so they match.
  static const _icons = [
    Icons.home_outlined,
    Icons.calendar_month_outlined,
    Icons.bar_chart_rounded,
    Icons.person_outline,
  ];

  static const labels = ['Home', 'Calendar', 'Progress', 'Profile'];

  static const _height = 58.0;
  static const _pillInset = 6.0; // gap between the sliding pill and the bar
  static const _slide = Duration(milliseconds: 380);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _height,
      decoration: BoxDecoration(
        color: AppColors.navBar,
        borderRadius: BorderRadius.circular(_height / 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),

      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth / _icons.length;
          return Stack(
            children: [
              // Layer 1: the sliding pill. AnimatedPositioned animates its "left" whenever activeIndex changes, so it glides.
              AnimatedPositioned(
                duration: _slide,
                curve: Curves.easeOutBack, // tiny overshoot = playful settle
                left: activeIndex * slotWidth + _pillInset,
                top: _pillInset,
                bottom: _pillInset,
                width: slotWidth - _pillInset * 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.forest,
                    borderRadius: BorderRadius.circular(_height / 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.forest.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              // Layer 2: the four tap targets with their icons.
              Row(
                children: [
                  for (var i = 0; i < _icons.length; i++)
                    Expanded(
                      child: _NavItem(
                        icon: _icons[i],
                        label: labels[i],
                        active: i == activeIndex,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkResponse(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Center(
            // Icon color fades between dark and white in step with the pill.
            child: TweenAnimationBuilder<Color?>(
              duration: BottomNavPill._slide,
              tween: ColorTween(end: active ? Colors.white : Colors.black87),
              builder: (context, color, _) =>
                  Icon(icon, size: 26, color: color),
            ),
          ),
        ),
      ),
    );
  }
}
