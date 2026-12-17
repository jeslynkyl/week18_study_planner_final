import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../utils/routes.dart';
import 'main_shell.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _lineWidth = 230.0;

  late final AnimationController _controller;
  late final Animation<double> _badge;
  late final Animation<double> _flip;
  late final Animation<double> _title;
  late final Animation<double> _lineDraw;
  late final Animation<double> _fill;
  late final Animation<double> _tagline;
  late final Animation<double> _dateBadge;
  Timer? _timer;
  bool _started = false;

  Animation<double> _part(double begin, double end, Curve curve) =>
      _controller.drive(CurveTween(curve: Interval(begin, end, curve: curve)));

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _badge = _part(0.0, 0.12, Curves.easeOutBack);
    _flip = _part(0.06, 0.34, Curves.easeOutCubic);
    _title = _part(0.20, 0.42, Curves.easeOutCubic);
    _lineDraw = _part(0.26, 0.44, Curves.easeOutCubic);
    _fill = _part(0.44, 0.98, Curves.easeInOut);
    _tagline = _part(0.50, 0.70, Curves.easeOut);
    _dateBadge = _part(0.60, 0.80, Curves.easeOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    final returning = context.read<AuthProvider>().isLoggedIn;
    _timer = Timer(Duration(milliseconds: returning ? 2700 : 3000), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final loggedIn = context.read<AuthProvider>().isLoggedIn;
    Navigator.of(context).pushReplacement(
      loggedIn
          ? fadeRoute(const MainShell())
          : irisRoute(const WelcomeScreen()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String get _dateText {
    final now = DateTime.now();
    final wd = weekdayName(now.weekday).substring(0, 3).toUpperCase();
    final mo = monthName(now.month).substring(0, 3).toUpperCase();
    return '$wd  ${now.day} $mo ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.forest,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Soft spotlight behind the logo.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.1),
                radius: 0.85,
                colors: [Color(0xFF3D6445), AppColors.forest],
              ),
            ),
          ),
          // Faint dot grid: a "notebook" texture at ~5% opacity.
          const CustomPaint(painter: _DotGridPainter()),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLogo(),
                const SizedBox(height: 28),
                _buildTitleAndTrack(),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _tagline,
                  child: const Text(
                    'Organize your focus',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      fontFamily: 'Georgia',
                      fontFamilyFallback: ['Times New Roman', 'serif'],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FadeTransition(
                  opacity: _dateBadge,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white38),
                    ),
                    child: Text(
                      _dateText,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontFamily: 'Consolas',
                        fontFamilyFallback: ['Courier New', 'monospace'],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return ScaleTransition(
      scale: _badge,
      child: Container(
        width: 124,
        height: 124,
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Color(0xFFF2EFE6),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: _flip,
          child: Image.asset('assets/images/logo.png'),
          builder: (_, child) => Opacity(
            opacity: _flip.value.clamp(0.0, 1.0),
            child: Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.002)
                ..rotateY(-math.pi / 2 * (1 - _flip.value)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleAndTrack() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ClipRect hides the text below its box, so it looks like it comes up from behind the line.
        ClipRect(
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(_title),
            child: const Text(
              'STUDY PLANNER',
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => Container(
            width: _lineWidth * _lineDraw.value,
            height: 4,
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              widthFactor: _fill.value,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.05);
    const gap = 24.0;
    for (var y = gap / 2; y < size.height; y += gap) {
      for (var x = gap / 2; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
