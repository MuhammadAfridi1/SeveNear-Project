// Draws the launcher-icon PNGs in assets/branding/ from the logo code in
// lib/core/widgets/brand.dart, so the app icon always matches the in-app logo.
//
//   1. flutter test tool/brand_assets_test.dart
//   2. dart run flutter_launcher_icons

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servenear/core/theme/app_colors.dart';
import 'package:servenear/core/widgets/brand.dart';

const _size = 1024.0;

void main() {
  testWidgets('export brand assets', (tester) async {
    // Classic square icon (iOS, web, older Android). The OS rounds it.
    await _export(tester, 'app_icon.png', const _Gradient(child: _Mark(0.62)));
    // Android adaptive icon layers. The launcher crops them to its shape.
    await _export(tester, 'app_icon_background.png', const _Gradient());
    await _export(tester, 'app_icon_foreground.png', const _Mark(0.64));
    // Android 13+ "themed icons" use a single-colour version.
    await _export(tester, 'app_icon_monochrome.png', const _Mark(0.64, monochrome: true));
  });
}

Future<void> _export(WidgetTester tester, String name, Widget art) async {
  tester.view.physicalSize = const Size.square(_size);
  tester.view.devicePixelRatio = 1;
  final key = GlobalKey();
  await tester.pumpWidget(
    Center(
      child: RepaintBoundary(
        key: key,
        child: SizedBox.square(dimension: _size, child: art),
      ),
    ),
  );
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('assets/branding/$name').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

class _Gradient extends StatelessWidget {
  const _Gradient({this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: child == null ? null : Center(child: child),
      );
}

/// The pin mark at [scale] of the canvas, nudged down slightly so it looks
/// optically centred.
class _Mark extends StatelessWidget {
  const _Mark(this.scale, {this.monochrome = false});

  final double scale;
  final bool monochrome;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, 0.08),
      child: CustomPaint(
        size: Size.square(_size * scale),
        painter: ServeNearMarkPainter(houseAsHole: monochrome),
      ),
    );
  }
}
