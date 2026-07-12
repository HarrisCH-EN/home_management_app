import 'package:flutter/widgets.dart';

/// Hosts the routed [child] from GoRouter's [ShellRoute].
///
/// Do not wrap the router-provided child in AnimatedSwitcher/KeyedSubtree
/// transitions here: GoRouter pages carry internal global keys and can trigger
/// duplicate-key exceptions while an outgoing routed child is still mounted.
class ShellRouteBody extends StatelessWidget {
  final Widget child;

  const ShellRouteBody({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
