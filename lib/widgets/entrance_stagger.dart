import 'package:material_ui/material_ui.dart';

class EntranceStagger extends StatefulWidget {
  final int count;
  final Widget Function(
    BuildContext context,
    Widget Function(int index, Widget child) reveal,
  )
  builder;

  const EntranceStagger({
    super.key,
    required this.count,
    required this.builder,
  });

  @override
  State<EntranceStagger> createState() => _EntranceStaggerState();
}

class _EntranceStaggerState extends State<EntranceStagger>
    with SingleTickerProviderStateMixin {
  static const _step = 45;
  static const _each = 320;
  static const _lift = 16.0;

  late final AnimationController _controller;

  int get _totalMs => _each + (widget.count - 1) * _step;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalMs),
    );
  }

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduce-motion setting: show everything immediately.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    // If this screen is still sliding in (Welcome -> Login),
    //wait until the page has mostly landed so the parts do not animate out of sight.
    final routeAnimation = ModalRoute.of(context)?.animation;
    if (routeAnimation == null ||
        routeAnimation.status == AnimationStatus.completed) {
      _controller.forward();
    } else {
      _routeAnimation = routeAnimation..addListener(_onRouteTick);
      _onRouteTick();
    }
  }

  Animation<double>? _routeAnimation;

  void _onRouteTick() {
    final a = _routeAnimation;
    if (a == null) return;
    if (a.value >= 0.55 || a.status == AnimationStatus.completed) {
      a.removeListener(_onRouteTick);
      _routeAnimation = null;
      if (mounted) _controller.forward();
    }
  }

  @override
  void dispose() {
    _routeAnimation?.removeListener(_onRouteTick);
    _controller.dispose();
    super.dispose();
  }

  Widget _reveal(int index, Widget child) {
    final begin = (index * _step) / _totalMs;
    final end = (index * _step + _each) / _totalMs;
    final t = _controller.drive(
      CurveTween(
        curve: Interval(begin, end.clamp(0.0, 1.0), curve: Curves.easeOutCubic),
      ),
    );
    return AnimatedBuilder(
      animation: t,
      child: child,
      builder: (_, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(
          offset: Offset(0, _lift * (1 - t.value)),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _reveal);
}
