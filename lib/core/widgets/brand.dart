import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The ServeNear mark: a map pin ("near you") holding a little house
/// ("help at home").
///
/// It is drawn in code, so it is razor-sharp at every size. The same painter
/// produces the launcher icons (see `tool/brand_assets_test.dart`).
class ServeNearMark extends StatelessWidget {
  const ServeNearMark({
    super.key,
    this.size = 48,
    this.pinColor = Colors.white,
    this.houseColor = AppColors.accent,
    this.showShadow = true,
  });

  final double size;
  final Color pinColor;
  final Color houseColor;

  /// Small oval under the pin tip, like the pin is standing on the map.
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'ServeNear logo',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: ServeNearMarkPainter(
          pinColor: pinColor,
          houseColor: houseColor,
          showShadow: showShadow,
        ),
      ),
    );
  }
}

/// Paints the mark inside a square canvas. All coordinates are fractions of
/// the canvas size, so it scales perfectly.
class ServeNearMarkPainter extends CustomPainter {
  const ServeNearMarkPainter({
    this.pinColor = Colors.white,
    this.houseColor = AppColors.accent,
    this.showShadow = true,
    this.houseAsHole = false,
  });

  final Color pinColor;
  final Color houseColor;
  final bool showShadow;

  /// When true the house is cut out of the pin instead of painted on top
  /// (used for the single-colour Android "themed" icon).
  final bool houseAsHole;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    Offset at(double x, double y) => Offset(x * s, y * s);

    // ---- Pin: a circle that narrows to a point ----
    final center = at(0.5, 0.40);
    final radius = 0.35 * s;
    final tip = at(0.5, 0.92);
    // Angle between "straight down" and the point where the sides touch
    // the circle.
    final touch = math.acos(radius / (tip.dy - center.dy));
    final start = math.pi / 2 - touch;
    final pin = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        center.dx + radius * math.cos(start),
        center.dy + radius * math.sin(start),
      )
      ..arcTo(
        Rect.fromCircle(center: center, radius: radius),
        start,
        -(2 * math.pi - 2 * touch),
        false,
      )
      ..close();

    // ---- House: roof + walls, with a door cut out ----
    final house = Path()
      ..moveTo(0.5 * s, 0.215 * s)
      ..lineTo(0.715 * s, 0.405 * s)
      ..lineTo(0.645 * s, 0.405 * s)
      ..lineTo(0.645 * s, 0.57 * s)
      ..lineTo(0.355 * s, 0.57 * s)
      ..lineTo(0.355 * s, 0.405 * s)
      ..lineTo(0.285 * s, 0.405 * s)
      ..close();
    final door = Path()
      ..addRRect(RRect.fromRectAndCorners(
        Rect.fromLTRB(0.462 * s, 0.465 * s, 0.538 * s, 0.575 * s),
        topLeft: Radius.circular(0.038 * s),
        topRight: Radius.circular(0.038 * s),
      ));
    final houseWithDoor = Path.combine(PathOperation.difference, house, door);

    if (showShadow) {
      canvas.drawOval(
        Rect.fromCenter(center: at(0.5, 0.95), width: 0.3 * s, height: 0.06 * s),
        Paint()..color = pinColor.withValues(alpha: 0.28),
      );
    }

    // A thin stroke with round joins softens the pin tip and house corners.
    Paint fill(Color color) => Paint()
      ..color = color
      ..isAntiAlias = true;
    Paint soften(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * s
      ..strokeJoin = StrokeJoin.round;

    if (houseAsHole) {
      // Draw on a separate layer so "clear" only erases our own pin.
      canvas.saveLayer(Offset.zero & size, Paint());
      canvas.drawPath(pin, fill(pinColor));
      canvas.drawPath(pin, soften(pinColor, 0.05));
      canvas.drawPath(house, Paint()..blendMode = BlendMode.clear);
      canvas.drawPath(
        house,
        soften(pinColor, 0.035)..blendMode = BlendMode.clear,
      );
      canvas.drawPath(door, fill(pinColor));
      canvas.restore();
      return;
    }

    canvas.drawPath(pin, fill(pinColor));
    canvas.drawPath(pin, soften(pinColor, 0.05));
    canvas.drawPath(houseWithDoor, fill(houseColor));
    canvas.drawPath(house, soften(houseColor, 0.035));
    canvas.drawPath(door, fill(pinColor));
  }

  @override
  bool shouldRepaint(ServeNearMarkPainter old) =>
      old.pinColor != pinColor ||
      old.houseColor != houseColor ||
      old.showShadow != showShadow ||
      old.houseAsHole != houseAsHole;
}

/// The mark on the brand gradient, shaped like the app icon.
class LogoTile extends StatelessWidget {
  const LogoTile({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.30),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: ServeNearMark(size: size * 0.66),
    );
  }
}

/// "servenear" wordmark. "near" is highlighted.
class ServeNearWordmark extends StatelessWidget {
  const ServeNearWordmark({super.key, this.size = 24, this.onDark = false});

  final double size;

  /// Use white text when placed on the brand gradient.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: size,
          height: 1.1,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.045 * size,
          color: onDark ? Colors.white : AppColors.ink,
        ),
        children: [
          const TextSpan(text: 'serve'),
          TextSpan(
            text: 'near',
            style: TextStyle(
              color: onDark ? const Color(0xFFFFB59C) : AppColors.primary,
            ),
          ),
          const TextSpan(
            text: '.',
            style: TextStyle(color: AppColors.accent),
          ),
        ],
      ),
      semanticsLabel: 'ServeNear',
    );
  }
}

/// Logo tile + wordmark side by side.
class ServeNearLogo extends StatelessWidget {
  const ServeNearLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoTile(size: size),
        SizedBox(width: size * 0.28),
        ServeNearWordmark(size: size * 0.62),
      ],
    );
  }
}
