import 'dart:ui';

import 'package:flutter/material.dart';

/// A reusable glassmorphic container widget that provides a frosted-glass
/// effect using [BackdropFilter] and semi-transparent overlays.
///
/// This widget is the foundational visual building block of the Logbook KKN
/// app's premium dark UI. It clips its child within rounded corners, applies
/// a Gaussian blur to the content behind it, and overlays a translucent white
/// surface with a subtle border.
///
/// ```dart
/// GlassmorphicCard(
///   padding: EdgeInsets.all(20),
///   child: Text('Hello'),
/// )
/// ```
class GlassmorphicCard extends StatelessWidget {
  /// The widget to display inside the glassmorphic container.
  final Widget child;

  /// Inner padding applied around [child]. Defaults to `EdgeInsets.all(16)`.
  final EdgeInsetsGeometry padding;

  /// Outer margin around the entire card. Defaults to `EdgeInsets.zero`.
  final EdgeInsetsGeometry margin;

  /// Corner radius of the card. Defaults to `20`.
  final double borderRadius;

  /// Optional explicit width constraint.
  final double? width;

  /// Optional explicit height constraint.
  final double? height;

  const GlassmorphicCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 20,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1.5,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
