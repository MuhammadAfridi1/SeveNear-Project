import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:servenear/app.dart';
import 'package:servenear/injection_container.dart';

import 'fake_backend.dart';

/// A real Android phone screen, in logical pixels.
class Phone {
  const Phone(this.name, this.width, this.height, {this.dpr = 2.75});

  final String name;
  final double width;
  final double height;
  final double dpr;

  @override
  String toString() => '$name (${width.toInt()}x${height.toInt()})';
}

/// From tiny budget phones to foldables and landscape.
const phones = [
  Phone('Small (Galaxy A01 Core / Android Go)', 320, 640, dpr: 2),
  Phone('Compact (Galaxy A12)', 360, 760, dpr: 2),
  Phone('Common (Pixel 7a)', 393, 851),
  Phone('Large (Galaxy S24 Ultra)', 412, 915, dpr: 3.5),
  Phone('Landscape phone', 851, 393),
  Phone('Foldable open (Galaxy Z Fold)', 690, 838, dpr: 2.6),
];

/// Starts the full app on [backend] with the given screen size.
Future<void> pumpServeNear(
  WidgetTester tester,
  FakeBackend backend, {
  Phone phone = const Phone('Default', 412, 915),
  bool onboardingDone = true,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = Size(phone.width * phone.dpr, phone.height * phone.dpr);
  tester.view.devicePixelRatio = phone.dpr;
  // Status bar on top, gesture bar at the bottom, like a real phone.
  tester.view.padding = FakeViewPadding(top: 24 * phone.dpr, bottom: 16 * phone.dpr);
  tester.view.viewPadding = FakeViewPadding(top: 24 * phone.dpr, bottom: 16 * phone.dpr);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final container = InjectionContainer(
    authRepository: backend,
    catalogRepository: backend,
    bookingRepository: backend,
    adminRepository: backend,
    onboardingRepository: FakeOnboardingRepository(isCompleted: onboardingDone),
    splashDuration: const Duration(milliseconds: 10),
  );
  await tester.pumpWidget(ServeNearApp(container: container));
  await settle(tester);
}

/// Lets streams deliver and animations finish. (We cannot use
/// `pumpAndSettle` everywhere because loaders animate forever.)
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Navigates like a deep link, e.g. `go(tester, '/explore')`.
Future<void> go(WidgetTester tester, String location) async {
  final context = tester.element(find.byType(Scaffold).first);
  GoRouter.of(context).go(location);
  await settle(tester);
}

/// Scrolls [finder] into view and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await settle(tester);
}

/// The path of the top-most screen (including pushed ones).
String currentPath(WidgetTester tester) {
  final context = tester.element(find.byType(Scaffold).first);
  return GoRouter.of(context).state.matchedLocation;
}
