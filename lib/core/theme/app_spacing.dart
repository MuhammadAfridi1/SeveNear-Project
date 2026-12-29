import 'package:flutter/widgets.dart';

/// Spacing scale. Use these instead of random numbers so every screen
/// breathes the same way: `const Gap(Space.md)`.
abstract final class Space {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radius scale.
abstract final class Radii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
}

/// Empty space of [size] in both directions.
///
/// Works inside both a [Row] and a [Column], so you never have to think
/// about `width:` vs `height:`.
class Gap extends StatelessWidget {
  const Gap(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}
