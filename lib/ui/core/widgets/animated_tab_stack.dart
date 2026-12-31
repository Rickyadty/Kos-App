import 'package:material_ui/material_ui.dart';

/// A stateful tab container that preserves every child's state (like
/// [IndexedStack]) while animating smoothly between tab switches with a
/// directional slide, fade, and subtle scale transition.
class AnimatedTabStack extends StatefulWidget {
  const AnimatedTabStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 260),
  }) : assert(children.length > 0, 'Provide at least one child'),
       assert(index >= 0 && index < children.length, 'index out of range');

  final int index;
  final List<Widget> children;
  final Duration duration;

  @override
  State<AnimatedTabStack> createState() => _AnimatedTabStackState();
}

class _AnimatedTabStackState extends State<AnimatedTabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;
  int? _previousIndex;
  double _direction = 1.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _previousIndex = null;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant AnimatedTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.index != widget.index) {
      _direction = widget.index > oldWidget.index ? 1.0 : -1.0;
      _previousIndex = oldWidget.index;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curved,
      builder: (context, _) {
        final t = _curved.value;
        final isAnimating = _previousIndex != null && t < 1.0;

        return Stack(
          fit: StackFit.expand,
          children: List.generate(widget.children.length, (i) {
            final child = widget.children[i];
            final isIncoming = i == widget.index;
            final isOutgoing = isAnimating && i == _previousIndex;

            if (!isIncoming && !isOutgoing) {
              return Offstage(
                offstage: true,
                child: TickerMode(
                  enabled: false,
                  child: child,
                ),
              );
            }

            if (isIncoming) {
              final dx = isAnimating ? (1.0 - t) * 0.06 * _direction : 0.0;
              final opacity = isAnimating ? t.clamp(0.0, 1.0) : 1.0;
              final scale = isAnimating ? (0.985 + 0.015 * t) : 1.0;

              return TickerMode(
                enabled: true,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: FractionalTranslation(
                      translation: Offset(dx, 0),
                      child: child,
                    ),
                  ),
                ),
              );
            }

            // Outgoing child
            final dx = -t * 0.04 * _direction;
            final opacity = (1.0 - t).clamp(0.0, 1.0);
            return IgnorePointer(
              child: TickerMode(
                enabled: false,
                child: Opacity(
                  opacity: opacity,
                  child: FractionalTranslation(
                    translation: Offset(dx, 0),
                    child: child,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
