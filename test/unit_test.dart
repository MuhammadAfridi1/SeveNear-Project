import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servenear/core/theme/app_theme.dart';
import 'package:servenear/core/utils/formatters.dart';
import 'package:servenear/core/utils/validators.dart';
import 'package:servenear/features/auth/domain/entities/app_user.dart';
import 'package:servenear/features/auth/domain/usecases/auth_usecases.dart';
import 'package:servenear/features/bookings/domain/entities/booking.dart';
import 'package:servenear/features/bookings/domain/usecases/booking_usecases.dart';
import 'package:servenear/features/bookings/presentation/widgets/booking_card.dart';
import 'package:servenear/features/bookings/presentation/widgets/booking_filter.dart';
import 'package:servenear/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:servenear/features/catalog/presentation/providers/catalog_provider.dart';

import 'helpers/fake_backend.dart';

Booking _booking(BookingStatus status, {String notes = ''}) => Booking(
      id: 'abcd1234',
      serviceId: 's1',
      serviceTitle: 'Electrical repair',
      categoryIconKey: 'electrical',
      customerId: 'c1',
      customerName: 'Ayesha Malik',
      providerId: 'p1',
      providerName: 'Ali Khan',
      scheduledAt: DateTime(2026, 12, 4, 10),
      address: 'University Town, Peshawar',
      notes: notes,
      price: 1500,
      status: status,
    );

void main() {
  group('Validators', () {
    test('phone accepts local and international Pakistani formats', () {
      expect(Validators.phone('0300 1234567'), isNull);
      expect(Validators.phone('+923001234567'), isNull);
      expect(Validators.phone('12345'), isNotNull);
    });

    test('email and password', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('price must be positive', () {
      expect(Validators.positiveNumber('0'), isNotNull);
      expect(Validators.positiveNumber('abc'), isNotNull);
      expect(Validators.positiveNumber('1500'), isNull);
    });
  });

  group('Formatters', () {
    test('price uses PKR grouping', () {
      expect(Formatters.price(1500), 'Rs. 1,500');
      expect(Formatters.price(125000), 'Rs. 125,000');
    });

    test('initials, first name and plural', () {
      expect(Formatters.initials('Ayesha Malik'), 'AM');
      expect(Formatters.initials('  '), '?');
      expect(Formatters.firstName('Ali Khan'), 'Ali');
      expect(Formatters.plural(1, 'service'), '1 service');
      expect(Formatters.plural(3, 'service'), '3 services');
    });

    test('relative days', () {
      final now = DateTime(2026, 12, 11, 9);
      expect(Formatters.relativeDay(DateTime(2026, 12, 11, 18), now: now), 'Today');
      expect(Formatters.relativeDay(DateTime(2026, 12, 12, 8), now: now), 'Tomorrow');
      expect(Formatters.relativeDay(DateTime(2026, 12, 15), now: now), 'Tue, 15 Dec');
    });

    test('greeting follows the time of day', () {
      expect(Formatters.greeting(DateTime(2026, 1, 1, 8)), 'Good morning');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 14)), 'Good afternoon');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 20)), 'Good evening');
    });
  });

  group('Domain rules', () {
    test('only approved, active providers can publish services', () {
      const pending = AppUser(
        uid: 'u',
        name: 'Ali',
        email: 'a@b.c',
        phone: '',
        city: 'Peshawar',
        role: UserRole.provider,
        isApproved: false,
      );
      expect(pending.canPublishServices, isFalse);
      expect(pending.status, AccountStatus.pending);
    });

    test('customers can cancel only pending bookings', () {
      expect(_booking(BookingStatus.pending).canCustomerCancel, isTrue);
      expect(_booking(BookingStatus.accepted).canCustomerCancel, isFalse);
    });

    test('open / dropped bookings', () {
      expect(_booking(BookingStatus.accepted).isOpen, isTrue);
      expect(_booking(BookingStatus.completed).isOpen, isFalse);
      expect(_booking(BookingStatus.rejected).isDropped, isTrue);
    });

    test('admins cannot self-register', () {
      expect(
        () => RegisterUser(FakeBackend()).call(
          name: 'X',
          email: 'x@y.z',
          phone: '03001234567',
          password: 'secret123',
          city: 'Peshawar',
          role: UserRole.admin,
        ),
        throwsArgumentError,
      );
    });

    test('bookings must be in the future', () {
      expect(
        () => CreateBooking(FakeBackend()).call(_booking(BookingStatus.pending)),
        throwsArgumentError,
      );
    });
  });

  group('BookingFilter', () {
    final all = BookingStatus.values.map(_booking).toList();

    test('customer tabs', () {
      expect(BookingFilter.active.apply(all).map((b) => b.status),
          [BookingStatus.pending, BookingStatus.accepted]);
      expect(BookingFilter.closed.apply(all).map((b) => b.status),
          [BookingStatus.rejected, BookingStatus.cancelled]);
      expect(BookingFilter.all.apply(all), hasLength(5));
    });

    test('provider tabs', () {
      expect(BookingFilter.newRequests.apply(all).single.status, BookingStatus.pending);
      expect(BookingFilter.upcoming.apply(all).single.status, BookingStatus.accepted);
    });
  });

  group('CatalogProvider', () {
    CatalogProvider build(FakeBackend backend) => CatalogProvider(
          watchCategories: WatchCategories(backend),
          watchActiveServices: WatchActiveServices(backend),
          saveCategory: SaveCategory(backend),
          deleteCategory: DeleteCategory(backend),
          seedDefaultCategories: SeedDefaultCategories(backend),
        );

    test('search, category filter and sort', () async {
      final backend = FakeBackend();
      final catalog = build(backend)..bind(backend.users['cust']);
      await Future<void>.delayed(Duration.zero);

      // Hidden services never reach customers.
      expect(catalog.services.any((s) => !s.isActive), isFalse);

      catalog.setQuery('peshawar');
      expect(catalog.filteredServices.every((s) => s.city == 'Peshawar'), isTrue);

      catalog
        ..setQuery('')
        ..selectCategory('cat-el');
      expect(catalog.filteredServices.map((s) => s.categoryId).toSet(), {'cat-el'});

      catalog
        ..clearFilters()
        ..setSort(ServiceSort.priceLowToHigh);
      final prices = catalog.filteredServices.map((s) => s.price).toList();
      expect(prices, [...prices]..sort());

      expect(catalog.serviceCountIn('cat-el'), 2);
      final fan = catalog.serviceById('s-fan')!;
      expect(catalog.moreFromProvider(fan).map((s) => s.id), ['s-wiring']);
      catalog.dispose();
    });
  });

  group('BookingCard', () {
    Future<void> pumpCard(WidgetTester tester, Widget card) => tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(body: SingleChildScrollView(child: card)),
          ),
        );

    testWidgets('customer view shows details and only the given actions',
        (tester) async {
      var cancelled = false;
      await pumpCard(
        tester,
        BookingCard(
          booking: _booking(BookingStatus.pending, notes: 'Fan wobbles'),
          viewer: BookingViewer.customer,
          onCancel: () => cancelled = true,
        ),
      );

      expect(find.text('#SN-ABCD'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('with Ali Khan'), findsOneWidget);
      expect(find.text('Rs. 1,500'), findsOneWidget);
      expect(find.text('Fan wobbles'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);

      await tester.tap(find.text('Cancel booking'));
      expect(cancelled, isTrue);
    });

    testWidgets('provider view of a new request offers accept / reject',
        (tester) async {
      await pumpCard(
        tester,
        BookingCard(
          booking: _booking(BookingStatus.pending),
          viewer: BookingViewer.provider,
          onAccept: () {},
          onReject: () {},
        ),
      );
      expect(find.text('for Ayesha Malik'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Reject'), findsOneWidget);
    });

    testWidgets('dropped bookings explain what happened', (tester) async {
      await pumpCard(
        tester,
        BookingCard(booking: _booking(BookingStatus.rejected), viewer: BookingViewer.customer),
      );
      expect(find.text('The provider could not take this job.'), findsOneWidget);
    });
  });
}
