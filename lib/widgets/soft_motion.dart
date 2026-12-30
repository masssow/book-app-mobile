// File: lib/widgets/soft_motion.dart
import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/app_theme.dart';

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

/// Surligne [child] à son apparition, puis s'efface : montre le passage vers
/// lequel on vient de défiler. Le texte lui-même ne bouge pas.
class ArrivalHighlight extends StatelessWidget {
  final Widget child;

  const ArrivalHighlight({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0.35, end: 0),
      duration: AppMotion.highlight,
      // Reste bien visible pendant le défilement avant de s'effacer.
      curve: const Interval(0.5, 1),
      builder:
          (_, alpha, child) => DecoratedBox(
            decoration: BoxDecoration(
              color: AppTheme.gold.withValues(alpha: alpha),
              borderRadius: BorderRadius.circular(6),
            ),
            child: child,
          ),
      child: child,
    );
  }
}
