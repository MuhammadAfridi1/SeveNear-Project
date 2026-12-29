// Renders every screen to PNG with the real fonts, using demo data.
// Handy for design reviews and app-store images.
//
//   flutter test tool/screenshots_test.dart --update-goldens \
//     --dart-define=OUT=C:/path/to/folder
//
// Optional: --dart-define=WIDTH=360 --dart-define=HEIGHT=760

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servenear/core/router/app_routes.dart';
import 'package:servenear/core/theme/app_theme.dart';
import 'package:servenear/features/auth/presentation/pages/splash_page.dart';

import '../test/helpers/fake_backend.dart';
import '../test/helpers/test_app.dart';

const _out = String.fromEnvironment('OUT', defaultValue: 'build/screenshots');
const _width = int.fromEnvironment('WIDTH', defaultValue: 393);
const _height = int.fromEnvironment('HEIGHT', defaultValue: 851);
const _phone = Phone('Screenshot', _width + 0.0, _height + 0.0, dpr: 2);

/// Loads Plus Jakarta Sans and the Material icon font (tests use a blocky
/// placeholder font otherwise).
Future<void> _loadFonts() async {
  final jakarta = FontLoader(AppTheme.fontFamily);
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/PlusJakartaSans-$weight.ttf').readAsBytesSync();
    jakarta.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await jakarta.load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? 'C:/flutter';
  final icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync()))))
        .load();
  }
}

Future<void> _shot(String name) => expectLater(
      find.byType(MaterialApp).first,
      matchesGoldenFile(Uri.file('$_out/$name.png')),
    );

Future<void> _scrollDown(WidgetTester tester, double by) async {
  final scrollable = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  await tester.drag(scrollable.first, Offset(0, -by), warnIfMissed: false);
  await settle(tester);
}

/// Like `testWidgets`, but with real soft shadows (tests normally draw
/// them as hard black outlines).
void _screenshotTest(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    debugDisableShadows = false;
    try {
      await body(tester);
    } finally {
      debugDisableShadows = true;
    }
  });
}

void main() {
  setUpAll(_loadFonts);

  _screenshotTest('splash', (tester) async {
    tester.view.physicalSize = const Size(_width * 2, _height * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashPage(),
    ));
    await tester.pump(const Duration(seconds: 1));
    await _shot('01_splash');
  });

  _screenshotTest('onboarding', (tester) async {
    await pumpServeNear(tester, FakeBackend(), phone: _phone, onboardingDone: false);
    await _shot('02_onboarding_1');
    await tapOn(tester, find.text('Next'));
    await _shot('02_onboarding_2');
    await tapOn(tester, find.text('Next'));
    await _shot('02_onboarding_3');
  });

  _screenshotTest('signed out', (tester) async {
    await pumpServeNear(tester, FakeBackend(), phone: _phone);
    await _shot('03_welcome');
    await go(tester, AppRoutes.login);
    await _shot('04_login');
    await go(tester, AppRoutes.register);
    await tapOn(tester, find.text('Offer services'));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await settle(tester);
    await _shot('05_register');
  });

  _screenshotTest('customer', (tester) async {
    await pumpServeNear(tester, FakeBackend(signedInUid: 'cust'), phone: _phone);
    await _shot('10_home');
    await _scrollDown(tester, 735);
    await _shot('11_home_scrolled');
    await go(tester, AppRoutes.explore);
    await _shot('12_explore');
    await go(tester, '/service/s-fan');
    await _shot('13_service_details');
    await go(tester, '/book/s-fan');
    await _shot('14_booking_form');
    await _scrollDown(tester, 600);
    await tester.enterText(find.byType(TextFormField).at(0), 'House 7, Street 3, Hayatabad');
    await tester.enterText(find.byType(TextFormField).at(1), 'Install one ceiling fan in the bedroom.');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester);
    await _shot('15_booking_form_scrolled');
    await tapOn(tester, find.text('Request booking'));
    await _shot('16_my_bookings');
    await go(tester, AppRoutes.profile);
    await tester.pump(const Duration(seconds: 5)); // let the message disappear
    await settle(tester);
    await _shot('17_profile');
  });

  _screenshotTest('provider', (tester) async {
    await pumpServeNear(tester, FakeBackend(signedInUid: 'pro'), phone: _phone);
    await _shot('20_provider_dashboard');
    await go(tester, AppRoutes.providerServices);
    await _shot('21_provider_services');
    await go(tester, AppRoutes.providerRequests);
    await _shot('22_provider_requests');
    await go(tester, AppRoutes.providerServiceForm);
    await tapOn(tester, find.text('Plumbing'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Geyser repair');
    await tester.enterText(find.byType(TextFormField).at(1), '1800');
    await tester.enterText(find.byType(TextFormField).at(2), 'Gas and electric geysers.');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester);
    await _scrollDown(tester, 600);
    await _shot('23_service_form');
  });

  _screenshotTest('admin', (tester) async {
    await pumpServeNear(tester, FakeBackend(signedInUid: 'admin'), phone: _phone);
    await _shot('30_admin_dashboard');
    await go(tester, AppRoutes.adminProviders);
    await _shot('31_admin_providers');
    await go(tester, AppRoutes.adminCategories);
    await _shot('32_admin_categories');
    await go(tester, AppRoutes.adminUsers);
    await _shot('33_admin_accounts');
  });

  // Evidence that the register form rejects bad input and accepts good input.
  _screenshotTest('register validation', (tester) async {
    final backend = FakeBackend();
    final accountsBefore = backend.users.length;
    await pumpServeNear(tester, backend, phone: _phone);
    await go(tester, AppRoutes.register);

    Future<void> fillAndSubmit(List<String> values, String shot) async {
      for (var i = 0; i < values.length; i++) {
        await tester.enterText(find.byType(TextFormField).at(i), values[i]);
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
      if (shot == 'v2_valid') {
        await tester.ensureVisible(find.text('Create account'));
        await settle(tester);
        await _shot(shot);
      }
      await tapOn(tester, find.text('Create account'));
    }

    // Name, email, phone, password.
    await fillAndSubmit(['', 'hina.test.pk', '12345', '123'], 'v1_invalid');
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter a valid number, e.g. 03XX XXXXXXX'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);
    expect(backend.users.length, accountsBefore);
    await _shot('v1_invalid');

    await fillAndSubmit(['Hina Gul', 'hina@test.pk', '0300 7654321', 'secret123'], 'v2_valid');
    expect(find.text('Enter a valid email address'), findsNothing);
    expect(backend.users.length, accountsBefore + 1);
    expect(currentPath(tester), AppRoutes.home);
    await _shot('v3_accepted');
  });
}
