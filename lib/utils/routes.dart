import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, _, _) => page,
  transitionDuration: const Duration(milliseconds: 450),
  reverseTransitionDuration: const Duration(milliseconds: 300),
  transitionsBuilder: (context, animation, _, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
      child: ScaleTransition(
        scale: animation.drive(
          Tween<double>(
            begin: 0.98,
            end: 1,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: child,
      ),
    );
  },
);

/// New page slides up from the bottom edge with a small overshoot, like a sheet.
/// (Kept for reuse; the intro flow now uses [sheetRoute] and [sharedAxisRoute].)
Route<T> slideUpRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, _, _) => page,
  transitionDuration: const Duration(milliseconds: 400),
  reverseTransitionDuration: const Duration(milliseconds: 300),
  transitionsBuilder: (context, animation, _, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
      ),
      child: FadeTransition(
        opacity: animation.drive(
          CurveTween(curve: const Interval(0, 0.6, curve: Curves.easeOut)),
        ),
        child: child,
      ),
    );
  },
);

/// Welcome -> Login: the new page rises from the bottom like a sheet.
/// Its top corners start rounded and straighten as it lands, a soft shadow fades away,
/// and the page underneath drifts up and dims (see [_dimBehind]).
Route<T> sheetRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, _, _) => page,
  transitionDuration: const Duration(milliseconds: 700),
  reverseTransitionDuration: const Duration(milliseconds: 400),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final rise = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return _slideAwayBehind(
      secondaryAnimation,
      AnimatedBuilder(
        animation: rise,
        child: child,
        builder: (_, child) {
          final left = 1 - rise.value.clamp(0.0, 1.0);
          final corners = BorderRadius.vertical(
            top: Radius.circular(36 * left),
          );
          return FractionalTranslation(
            translation: Offset(0, left),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: corners,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28 * left),
                    blurRadius: 30,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: ClipRRect(borderRadius: corners, child: child),
            ),
          );
        },
      ),
    );
  },
);

/// Login <-> Sign Up: a "shared axis" slide. The new page glides in from the right while fading in;
/// going back reverses it. The page underneath slides a little to the left and fades (see [_slideAwayBehind]).
Route<T> sharedAxisRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, _, _) => page,
  transitionDuration: const Duration(milliseconds: 480),
  reverseTransitionDuration: const Duration(milliseconds: 380),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return _slideAwayBehind(
      secondaryAnimation,
      SlideTransition(
        position: animation.drive(
          Tween<Offset>(
            begin: const Offset(0.22, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        ),
        child: FadeTransition(
          opacity: animation.drive(
            CurveTween(curve: const Interval(0, 0.75, curve: Curves.easeOut)),
          ),
          child: child,
        ),
      ),
    );
  },
);

Widget _dimBehind(Animation<double> secondary, Widget child) {
  return AnimatedBuilder(
    animation: secondary,
    child: child,
    builder: (_, child) {
      final t = Curves.easeOut.transform(secondary.value.clamp(0.0, 1.0));
      return Stack(
        fit: StackFit.expand,
        children: [
          FractionalTranslation(
            translation: Offset(0, -0.04 * t),
            child: child,
          ),
          if (t > 0)
            IgnorePointer(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.45 * t),
              ),
            ),
        ],
      );
    },
  );
}

Widget _slideAwayBehind(Animation<double> secondary, Widget child) {
  return SlideTransition(
    position: secondary.drive(
      Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-0.18, 0),
      ).chain(CurveTween(curve: Curves.easeInOutCubic)),
    ),
    child: FadeTransition(
      opacity: secondary.drive(
        Tween<double>(begin: 1, end: 0).chain(
          CurveTween(curve: const Interval(0, 0.8, curve: Curves.easeOut)),
        ),
      ),
      child: child,
    ),
  );
}

Route<T> irisRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, _, _) => page,
  transitionDuration: const Duration(milliseconds: 700),
  reverseTransitionDuration: const Duration(milliseconds: 300),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return _dimBehind(
      secondaryAnimation,
      AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (_, child) => ClipPath(
          clipper: _IrisClipper(
            Curves.easeInOutCubic.transform(animation.value),
          ),
          child: child,
        ),
      ),
    );
  },
);

class _IrisClipper extends CustomClipper<Path> {
  final double t; // 0 = nothing visible, 1 = everything visible
  const _IrisClipper(this.t);

  @override
  Path getClip(Size size) {
    // Half the diagonal is the radius that just covers every corner.
    final maxRadius =
        math.sqrt(size.width * size.width + size.height * size.height) / 2;
    return Path()..addOval(
      Rect.fromCircle(center: size.center(Offset.zero), radius: maxRadius * t),
    );
  }

  @override
  bool shouldReclip(_IrisClipper oldClipper) => oldClipper.t != t;
}
