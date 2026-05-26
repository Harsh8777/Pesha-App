import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Staggered animation wrapper for list items.
///
/// Wraps a child widget with a fade and slide-up animation
/// that triggers based on its index in the list, creating
/// a cascading entrance effect.
class AnimatedListItem extends StatelessWidget {
  const AnimatedListItem({
    super.key,
    required this.index,
    required this.child,
    this.duration = const Duration(milliseconds: 400),
    this.staggerDelay = const Duration(milliseconds: 50),
    this.slideOffset = 20.0,
  });

  /// Index of this item in the list (determines animation delay).
  final int index;

  /// The child widget to animate.
  final Widget child;

  /// Duration of the animation.
  final Duration duration;

  /// Delay between each item's animation start.
  final Duration staggerDelay;

  /// Vertical offset for the slide animation in pixels.
  final double slideOffset;

  @override
  Widget build(BuildContext context) {
    return child
        .animate(
          delay: staggerDelay * index,
        )
        .fadeIn(
          duration: duration,
          curve: Curves.easeOutCubic,
        )
        .slideY(
          begin: slideOffset / 100,
          end: 0,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
  }
}

/// Fade-in animation wrapper for single elements.
///
/// Simpler alternative to [AnimatedListItem] for elements
/// that don't need staggered timing.
class AnimatedFadeIn extends StatelessWidget {
  const AnimatedFadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 400),
  });

  /// The child widget to animate.
  final Widget child;

  /// Delay before the animation starts.
  final Duration delay;

  /// Duration of the fade animation.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return child
        .animate(delay: delay)
        .fadeIn(
          duration: duration,
          curve: Curves.easeOut,
        )
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          duration: duration,
          curve: Curves.easeOut,
        );
  }
}
