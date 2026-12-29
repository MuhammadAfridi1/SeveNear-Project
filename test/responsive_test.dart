// Opens every screen on a range of Android phone sizes (and with large
// text) and fails if anything overflows or throws.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servenear/core/router/app_routes.dart';
import 'package:servenear/core/theme/app_theme.dart';
import 'package:servenear/features/auth/presentation/pages/splash_page.dart';

import 'helpers/fake_backend.dart';
import 'helpers/test_app.dart';

/// Screens to visit for each signed-in role (`null` = signed out).
const _screens = <String?, List<String>>{
  null: [AppRoutes.welcome, AppRoutes.login, AppRoutes.register],
  'cust': [
    AppRoutes.home,
    AppRoutes.explore,
    AppRoutes.bookings,
    AppRoutes.profile,
    '/service/s-fan',
    '/book/s-fan',
  ],
  'pro': [
    AppRoutes.providerHome,
    AppRoutes.providerServices,
    AppRoutes.providerRequests,
    AppRoutes.providerProfile,
    AppRoutes.providerServiceForm,
  ],
  'newpro': [AppRoutes.providerHome, AppRoutes.providerServices],
  'admin': [
    AppRoutes.adminHome,
    AppRoutes.adminProviders,
    AppRoutes.adminCategories,
    AppRoutes.adminUsers,
    AppRoutes.account,
  ],
};

final _verticalScrollable = find.byWidgetPredicate(
  (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
);

/// Scrolls down to the bottom so lazily built content is laid out too.
Future<void> _scrollThrough(WidgetTester tester) async {
  if (_verticalScrollable.evaluate().isEmpty) return;
  for (var i = 0; i < 4; i++) {
    await tester.drag(_verticalScrollable.first, const Offset(0, -900),
        warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  for (final phone in phones) {
    for (final textScale in [1.0, 1.3]) {
      final label = '$phone, text x$textScale';

      testWidgets('splash fits: $label', (tester) async {
        tester.view.physicalSize = Size(phone.width * phone.dpr, phone.height * phone.dpr);
        tester.view.devicePixelRatio = phone.dpr;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const SplashPage()));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });

      testWidgets('onboarding fits: $label', (tester) async {
        await pumpServeNear(tester, FakeBackend(),
            phone: phone, textScale: textScale, onboardingDone: false);
        for (var slide = 0; slide < 3; slide++) {
          expect(tester.takeException(), isNull, reason: 'slide $slide');
          await tester.tap(find.byType(FilledButton).last);
          await settle(tester);
        }
      });

      for (final MapEntry(key: uid, value: routes) in _screens.entries) {
        testWidgets('${uid ?? 'signed-out'} screens fit: $label', (tester) async {
          await pumpServeNear(tester, FakeBackend(signedInUid: uid),
              phone: phone, textScale: textScale);
          for (final route in routes) {
            await go(tester, route);
            expect(currentPath(tester), route, reason: 'could not open $route');
            await _scrollThrough(tester);
            expect(tester.takeException(), isNull, reason: '$route on $label');
          }
        });
      }
    }
  }
}
