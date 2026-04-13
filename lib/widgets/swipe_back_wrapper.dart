import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Adds right-edge swipe-to-go-back gesture.
/// Left-edge is already handled by CupertinoPageRoute.
class SwipeBackWrapper extends StatefulWidget {
  final Widget child;

  const SwipeBackWrapper({super.key, required this.child});

  @override
  State<SwipeBackWrapper> createState() => _SwipeBackWrapperState();
}

class _SwipeBackWrapperState extends State<SwipeBackWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _resetAnim;
  double _dragOffset = 0;
  double _resetFrom = 0;
  bool _active = false;

  static const _edgeZone = 40.0;
  static const _popThresholdRatio = 0.25;
  static const _velocityThreshold = 600.0;

  @override
  void initState() {
    super.initState();
    _resetAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
        setState(() {
          _dragOffset = _resetFrom * (1 - _resetAnim.value);
        });
      });
  }

  @override
  void dispose() {
    _resetAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (d) {
        final x = d.globalPosition.dx;
        // Only activate on right edge (left edge handled by CupertinoPageRoute)
        _active = x >= screenWidth - _edgeZone;
        if (_active) {
          _resetAnim.stop();
          _dragOffset = 0;
        }
      },
      onHorizontalDragUpdate: (d) {
        if (!_active) return;
        setState(() {
          // Only allow swipe left (negative dx) from right edge
          _dragOffset += d.delta.dx;
          _dragOffset = _dragOffset.clamp(-screenWidth, 0);
        });
      },
      onHorizontalDragEnd: (d) {
        if (!_active) return;
        _active = false;

        final v = (d.primaryVelocity ?? 0).abs();
        if (_dragOffset.abs() > screenWidth * _popThresholdRatio ||
            v > _velocityThreshold) {
          if (context.canPop()) {
            context.pop();
            return;
          }
        }
        _resetFrom = _dragOffset;
        _resetAnim.forward(from: 0);
      },
      onHorizontalDragCancel: () {
        if (!_active) return;
        _active = false;
        _resetFrom = _dragOffset;
        _resetAnim.forward(from: 0);
      },
      child: _dragOffset == 0
          ? widget.child
          : Transform.translate(
              offset: Offset(_dragOffset, 0),
              child: widget.child,
            ),
    );
  }
}
