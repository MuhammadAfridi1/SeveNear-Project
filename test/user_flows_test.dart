// End-to-end user journeys through the real app (pages, providers, router),
// running on the in-memory FakeBackend instead of Firebase.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servenear/core/router/app_routes.dart';
import 'package:servenear/features/bookings/domain/entities/booking.dart';

import 'helpers/fake_backend.dart';
import 'helpers/test_app.dart';

Finder inDialog(String text) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

void main() {
  testWidgets('first launch shows onboarding, then the welcome screen',
      (tester) async {
    await pumpServeNear(tester, FakeBackend(), onboardingDone: false);
    expect(currentPath(tester), AppRoutes.onboarding);
    expect(find.text('Find trusted pros\nnear you'), findsOneWidget);

    await tapOn(tester, find.text('Next'));
    await tapOn(tester, find.text('Next'));
    expect(find.text('Verified. Reliable.\nLocal.'), findsOneWidget);
    await tapOn(tester, find.text('Get started'));

    expect(currentPath(tester), AppRoutes.welcome);
    expect(find.text('Trusted pros,\nright next door.'), findsOneWidget);
  });

  testWidgets('customer signs in, books a service and cancels it', (tester) async {
    final backend = FakeBackend();
    await pumpServeNear(tester, backend);

    // Sign in.
    await tapOn(tester, find.text('I already have an account'));
    await tester.enterText(find.byType(TextFormField).at(0), 'ayesha@test.pk');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tapOn(tester, find.text('Sign in'));
    expect(currentPath(tester), AppRoutes.home);
    expect(find.text('What can we help\nyou with today?'), findsOneWidget);

    // Open a service and book it.
    await tapOn(tester, find.text('Ceiling fan installation'));
    expect(currentPath(tester), AppRoutes.serviceDetails('s-fan'));
    expect(find.text('Verified provider · Peshawar'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('More from Ali'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('House wiring repair and fault finding'), findsOneWidget);

    await tapOn(tester, find.text('Book now'));
    expect(currentPath(tester), AppRoutes.book('s-fan'));

    // Address is required.
    await tapOn(tester, find.text('Request booking'));
    expect(find.text('Address is required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'House 7, Hayatabad');
    await tapOn(tester, find.text('Request booking'));
    expect(currentPath(tester), AppRoutes.bookings);
    final created = backend.bookings.last;
    expect(created.address, 'House 7, Hayatabad');
    expect(created.status, BookingStatus.pending);
    expect(created.scheduledAt.hour, 10); // default slot
    expect(created.customerName, 'Ayesha Malik');

    // Cancel the new booking (confirm in the dialog).
    final cancelledBefore =
        backend.bookings.where((b) => b.status == BookingStatus.cancelled).length;
    await tapOn(tester, find.text('Cancel booking'));
    await tapOn(tester, inDialog('Cancel booking'));
    final cancelledAfter =
        backend.bookings.where((b) => b.status == BookingStatus.cancelled).length;
    expect(cancelledAfter, cancelledBefore + 1);
    expect(find.text('Booking cancelled'), findsOneWidget);
  });

  testWidgets('explore: search, filter, sort and clear', (tester) async {
    await pumpServeNear(tester, FakeBackend(signedInUid: 'cust'));
    await go(tester, AppRoutes.explore);
    expect(find.text('4 services found'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'tap');
    await settle(tester);
    expect(find.text('1 service found'), findsOneWidget);
    expect(find.text('Leaking tap & pipe fix'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'zzz');
    await settle(tester);
    expect(find.text('No services found'), findsOneWidget);
    await tapOn(tester, find.text('Clear filters'));
    expect(find.text('4 services found'), findsOneWidget);

    await tapOn(tester, find.text('Plumbing'));
    expect(find.text('1 service found'), findsOneWidget);
  });

  testWidgets('provider accepts a request and completes a job', (tester) async {
    final backend = FakeBackend(signedInUid: 'pro');
    await pumpServeNear(tester, backend);
    expect(currentPath(tester), AppRoutes.providerHome);
    expect(find.text('Earned from completed jobs'), findsOneWidget);

    await tapOn(tester, find.text('Requests'));
    await tapOn(tester, find.text('Accept'));
    expect(
      backend.bookings.firstWhere((b) => b.id == 'k7p2m9xq').status,
      BookingStatus.accepted,
    );

    await tapOn(tester, find.text('Upcoming'));
    await tapOn(tester, find.text('Mark completed'));
    expect(
      backend.bookings.where((b) => b.status == BookingStatus.completed).length,
      2,
    );
  });

  testWidgets('provider publishes a new service', (tester) async {
    final backend = FakeBackend(signedInUid: 'pro');
    await pumpServeNear(tester, backend);
    await go(tester, AppRoutes.providerServices);
    expect(find.text('Room painting'), findsOneWidget);

    await tapOn(tester, find.text('New service'));
    expect(currentPath(tester), AppRoutes.providerServiceForm);

    // Validation.
    await tapOn(tester, find.text('Publish service'));
    expect(find.text('Choose a category'), findsOneWidget);

    await tapOn(tester, find.text('Plumbing'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Geyser repair');
    await tester.enterText(find.byType(TextFormField).at(1), '1800');
    await tester.enterText(find.byType(TextFormField).at(2), 'Gas and electric geysers.');
    await settle(tester);
    // Live preview shows the listing as customers will see it.
    expect(find.text('Geyser repair'), findsWidgets);

    await tapOn(tester, find.text('Publish service'));
    expect(currentPath(tester), AppRoutes.providerServices);
    final created = backend.services.firstWhere((s) => s.title == 'Geyser repair');
    expect(created.price, 1800);
    expect(created.categoryName, 'Plumbing');
    expect(created.providerId, 'pro');
  });

  testWidgets('provider hides a service with the switch', (tester) async {
    final backend = FakeBackend(signedInUid: 'pro');
    await pumpServeNear(tester, backend);
    await go(tester, AppRoutes.providerServices);
    await tapOn(tester, find.byType(Switch));
    expect(backend.services.where((s) => s.providerId == 'pro' && !s.isActive), hasLength(2));
  });

  testWidgets('unapproved provider cannot add services', (tester) async {
    await pumpServeNear(tester, FakeBackend(signedInUid: 'newpro'));
    expect(find.text('Verification in progress'), findsOneWidget);
    await tapOn(tester, find.text('Add a new service'));
    expect(find.text('You can add services after an administrator approves you.'),
        findsOneWidget);
    expect(currentPath(tester), AppRoutes.providerHome);
  });

  testWidgets('admin approves a provider and suspends a user', (tester) async {
    final backend = FakeBackend(signedInUid: 'admin');
    await pumpServeNear(tester, backend);
    expect(find.text('1 provider waiting'), findsOneWidget);

    await tapOn(tester, find.text('1 provider waiting'));
    expect(currentPath(tester), AppRoutes.adminProviders);
    await tapOn(tester, find.text('Approve'));
    expect(backend.users['newpro']!.isApproved, isTrue);

    await go(tester, AppRoutes.adminUsers);
    await tester.enterText(find.byType(TextField).first, 'ayesha');
    await settle(tester);
    await tapOn(tester, find.text('Suspend account'));
    await tapOn(tester, inDialog('Suspend'));
    expect(backend.users['cust']!.isActive, isFalse);
  });

  testWidgets('admin adds a category from the bottom sheet', (tester) async {
    final backend = FakeBackend(signedInUid: 'admin');
    await pumpServeNear(tester, backend);
    await go(tester, AppRoutes.adminCategories);

    await tapOn(tester, find.text('New category'));
    await tester.enterText(find.byType(TextFormField).last, 'Carpentry');
    await tapOn(tester, find.text('General'));
    await tapOn(tester, find.text('Save category'));
    expect(backend.categories.any((c) => c.name == 'Carpentry'), isTrue);
  });

  testWidgets('new provider registers and lands on a pending dashboard',
      (tester) async {
    final backend = FakeBackend();
    await pumpServeNear(tester, backend);

    await tapOn(tester, find.text('Create an account'));
    await tapOn(tester, find.text('Offer services'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Kamran Shah');
    await tester.enterText(find.byType(TextFormField).at(1), 'kamran@test.pk');
    await tester.enterText(find.byType(TextFormField).at(2), '0300 7654321');
    await tester.enterText(find.byType(TextFormField).at(3), 'secret123');
    await tapOn(tester, find.text('Create account'));

    expect(currentPath(tester), AppRoutes.providerHome);
    expect(find.text('Verification in progress'), findsOneWidget);
    final user = backend.users.values.firstWhere((u) => u.email == 'kamran@test.pk');
    expect(user.isApproved, isFalse);
  });

  testWidgets('wrong password and suspended accounts show a message',
      (tester) async {
    await pumpServeNear(tester, FakeBackend());
    await tapOn(tester, find.text('I already have an account'));

    await tester.enterText(find.byType(TextFormField).at(0), 'ayesha@test.pk');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-pass');
    await tapOn(tester, find.text('Sign in'));
    expect(find.text('Incorrect email or password.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'omar@test.pk');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tapOn(tester, find.text('Sign in'));
    expect(find.text('Your account has been suspended. Contact support.'), findsOneWidget);
    expect(currentPath(tester), AppRoutes.login);
  });

  testWidgets('a field error disappears once the field is corrected',
      (tester) async {
    await pumpServeNear(tester, FakeBackend());
    await go(tester, AppRoutes.register);
    await tapOn(tester, find.text('Create account'));
    expect(find.text('Full name is required'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Hina Gul');
    await settle(tester);
    expect(find.text('Full name is required'), findsNothing);
    expect(find.text('Email is required'), findsOneWidget);
  });

  testWidgets('profile can be edited and the user can sign out', (tester) async {
    final backend = FakeBackend(signedInUid: 'cust');
    await pumpServeNear(tester, backend);
    await go(tester, AppRoutes.profile);
    expect(find.text('Ayesha Malik'), findsOneWidget);

    await tapOn(tester, find.text('Edit profile'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Ayesha Khan');
    await tapOn(tester, find.text('Save changes'));
    expect(backend.users['cust']!.name, 'Ayesha Khan');
    expect(find.text('Profile updated'), findsOneWidget);

    await tapOn(tester, find.text('Sign out'));
    await tapOn(tester, inDialog('Sign out'));
    expect(currentPath(tester), AppRoutes.welcome);
  });

  testWidgets('roles cannot open each other\'s screens', (tester) async {
    await pumpServeNear(tester, FakeBackend(signedInUid: 'cust'));
    await go(tester, AppRoutes.adminHome);
    expect(currentPath(tester), AppRoutes.home);
    await go(tester, AppRoutes.providerServices);
    expect(currentPath(tester), AppRoutes.home);
  });
}
