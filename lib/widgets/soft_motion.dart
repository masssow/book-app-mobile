// File: lib/widgets/soft_motion.dart
import 'package:flutter/material.dart';

import '../theme/app_motion.dart';

/// Apparition unique en fondu et léger glissement. [index] décale les
/// éléments d'un même écran.
class FadeSlideIn extends StatefulWidget {
  final int index;
  final Widget child;

  const FadeSlideIn({super.key, this.index = 0, required this.child});

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _animation;

  @override
  void initState() {
    super.initState();
    final delay = AppMotion.stagger * widget.index;
    final total = delay + AppMotion.slow;
    _controller = AnimationController(vsync: this, duration: total)..forward();
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        delay.inMilliseconds / total.inMilliseconds,
        1,
        curve: AppMotion.curve,
      ),
    );
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: _animation.drive(
          Tween(begin: const Offset(0, 0.12), end: Offset.zero),
        ),
        child: widget.child,
      ),
    );
  }
}

/// Contenu dépliable : la hauteur s'anime, le contenu lui-même ne bouge pas.
class SoftExpand extends StatelessWidget {
  final bool expanded;
  final Widget child;

  const SoftExpand({super.key, required this.expanded, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.medium,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: expanded ? child : const SizedBox(width: double.infinity),
    );
  }
}
