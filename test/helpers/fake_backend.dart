import 'dart:async';

import 'package:servenear/core/errors/app_exception.dart';
import 'package:servenear/features/admin/domain/repositories/admin_repository.dart';
import 'package:servenear/features/auth/domain/entities/app_user.dart';
import 'package:servenear/features/auth/domain/repositories/auth_repository.dart';
import 'package:servenear/features/bookings/domain/entities/booking.dart';
import 'package:servenear/features/bookings/domain/repositories/booking_repository.dart';
import 'package:servenear/features/catalog/domain/entities/service_category.dart';
import 'package:servenear/features/catalog/domain/entities/service_listing.dart';
import 'package:servenear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:servenear/features/onboarding/domain/repositories/onboarding_repository.dart';

/// An in-memory "Firebase" for tests.
///
/// It implements every domain repository, so the real providers, pages and
/// router run unchanged on top of it. That is the payoff of clean
/// architecture: the UI does not know (or care) where the data comes from.
class FakeBackend
    implements AuthRepository, CatalogRepository, BookingRepository, AdminRepository {
  FakeBackend({String? signedInUid}) : _sessionUid = signedInUid {
    _seed();
  }

  // ---- In-memory "collections" ----
  final Map<String, AppUser> users = {};
  final Map<String, String> passwords = {};
  final List<ServiceCategory> categories = [];
  final List<ServiceListing> services = [];
  final List<Booking> bookings = [];

  String? _sessionUid;
  int _nextId = 1;
  final _changes = StreamController<void>.broadcast();

  /// Looks like a Firestore document id: short, random-looking letters.
  String _id(String prefix) =>
      '$prefix${(60466176 + _nextId++ * 7919003).toRadixString(36)}';
  void _changed() => _changes.add(null);

  /// Emits [read]'s value now and again after every change (like Firestore
  /// snapshots).
  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  // ===================== AuthRepository =====================

  @override
  Stream<AppUser?> watchSession() =>
      _watch(() => _sessionUid == null ? null : users[_sessionUid]);

  @override
  Future<void> signIn({required String email, required String password}) async {
    final match = users.values.where((u) => u.email == email);
    if (match.isEmpty || passwords[match.first.uid] != password) {
      throw const AppException('Incorrect email or password.');
    }
    _sessionUid = match.first.uid;
    _changed();
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required UserRole role,
  }) async {
    if (users.values.any((u) => u.email == email)) {
      throw const AppException('An account already exists for that email.');
    }
    final uid = _id('u');
    users[uid] = AppUser(
      uid: uid,
      name: name,
      email: email,
      phone: phone,
      city: city,
      role: role,
      isApproved: role != UserRole.provider,
      createdAt: DateTime(2026, 12, 1),
    );
    passwords[uid] = password;
    _sessionUid = uid;
    _changed();
  }

  @override
  Future<void> signOut() async {
    _sessionUid = null;
    _changed();
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String name,
    required String phone,
    required String city,
  }) async {
    users[uid] = users[uid]!.copyWith(name: name, phone: phone, city: city);
    _changed();
  }

  // ===================== CatalogRepository =====================

  @override
  Stream<List<ServiceCategory>> watchCategories() => _watch(
        () => [...categories]..sort((a, b) => a.name.compareTo(b.name)),
      );

  @override
  Stream<List<ServiceListing>> watchActiveServices() =>
      _watch(() => services.where((s) => s.isActive).toList());

  @override
  Stream<List<ServiceListing>> watchProviderServices(String providerId) =>
      _watch(() => services.where((s) => s.providerId == providerId).toList());

  @override
  Future<void> saveService(ServiceListing service) async {
    if (service.id.isEmpty) {
      services.insert(0, _withId(service, _id('s')));
    } else {
      final i = services.indexWhere((s) => s.id == service.id);
      services[i] = service;
    }
    _changed();
  }

  @override
  Future<void> setServiceActive(String serviceId, bool isActive) async {
    final i = services.indexWhere((s) => s.id == serviceId);
    services[i] = services[i].copyWith(isActive: isActive);
    _changed();
  }

  @override
  Future<void> deleteService(String serviceId) async {
    services.removeWhere((s) => s.id == serviceId);
    _changed();
  }

  @override
  Future<void> saveCategory(ServiceCategory category) async {
    if (category.id.isEmpty) {
      categories.add(ServiceCategory(
        id: _id('c'),
        name: category.name,
        iconKey: category.iconKey,
      ));
    } else {
      final i = categories.indexWhere((c) => c.id == category.id);
      categories[i] = category;
    }
    _changed();
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    categories.removeWhere((c) => c.id == categoryId);
    _changed();
  }

  @override
  Future<void> seedDefaultCategories() async {
    for (final (name, key) in [
      ('Electrical', 'electrical'),
      ('Plumbing', 'plumbing'),
      ('AC service', 'ac'),
    ]) {
      categories.add(ServiceCategory(id: _id('c'), name: name, iconKey: key));
    }
    _changed();
  }

  // ===================== BookingRepository =====================

  @override
  Stream<List<Booking>> watchBookings(String userId, UserRole role) => _watch(
        () => bookings
            .where((b) => role == UserRole.provider
                ? b.providerId == userId
                : b.customerId == userId)
            .toList()
          ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt)),
      );

  @override
  Future<void> createBooking(Booking booking) async {
    bookings.add(_bookingWith(booking, id: _id(''), status: BookingStatus.pending));
    _changed();
  }

  @override
  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    final i = bookings.indexWhere((b) => b.id == bookingId);
    bookings[i] = _bookingWith(bookings[i], status: status);
    _changed();
  }

  // ===================== AdminRepository =====================

  @override
  Stream<List<AppUser>> watchUsers() => _watch(() => users.values.toList());

  @override
  Future<void> setUserActive(String uid, bool isActive) async {
    users[uid] = _userWith(users[uid]!, isActive: isActive);
    _changed();
  }

  @override
  Future<void> setProviderApproved(String uid, bool isApproved) async {
    users[uid] = _userWith(users[uid]!, isApproved: isApproved);
    _changed();
  }

  @override
  Future<int> countBookings() async => bookings.length;

  // ===================== Helpers =====================

  AppUser _userWith(AppUser u, {bool? isActive, bool? isApproved}) => AppUser(
        uid: u.uid,
        name: u.name,
        email: u.email,
        phone: u.phone,
        city: u.city,
        role: u.role,
        isActive: isActive ?? u.isActive,
        isApproved: isApproved ?? u.isApproved,
        createdAt: u.createdAt,
      );

  ServiceListing _withId(ServiceListing s, String id) => ServiceListing(
        id: id,
        providerId: s.providerId,
        providerName: s.providerName,
        categoryId: s.categoryId,
        categoryName: s.categoryName,
        categoryIconKey: s.categoryIconKey,
        title: s.title,
        description: s.description,
        price: s.price,
        city: s.city,
        isActive: s.isActive,
        createdAt: DateTime.now(),
      );

  Booking _bookingWith(Booking b, {String? id, BookingStatus? status}) => Booking(
        id: id ?? b.id,
        serviceId: b.serviceId,
        serviceTitle: b.serviceTitle,
        categoryIconKey: b.categoryIconKey,
        customerId: b.customerId,
        customerName: b.customerName,
        providerId: b.providerId,
        providerName: b.providerName,
        scheduledAt: b.scheduledAt,
        address: b.address,
        notes: b.notes,
        price: b.price,
        status: status ?? b.status,
        createdAt: b.createdAt,
      );

  void addUser(AppUser user, {String password = 'secret123'}) {
    users[user.uid] = user;
    passwords[user.uid] = password;
  }

  /// Realistic demo data: every role, account state and booking status.
  void _seed() {
    addUser(AppUser(
      uid: 'cust',
      name: 'Ayesha Malik',
      email: 'ayesha@test.pk',
      phone: '03001234567',
      city: 'Peshawar',
      role: UserRole.customer,
      createdAt: DateTime(2026, 9, 14),
    ));
    addUser(AppUser(
      uid: 'pro',
      name: 'Ali Khan',
      email: 'ali@test.pk',
      phone: '03111234567',
      city: 'Peshawar',
      role: UserRole.provider,
      createdAt: DateTime(2026, 8, 2),
    ));
    addUser(const AppUser(
      uid: 'pro2',
      name: 'Bilal Ahmed',
      email: 'bilal@test.pk',
      phone: '03211234567',
      city: 'Islamabad',
      role: UserRole.provider,
    ));
    addUser(const AppUser(
      uid: 'newpro',
      name: 'Sana Tariq',
      email: 'sana@test.pk',
      phone: '03331234567',
      city: 'Lahore',
      role: UserRole.provider,
      isApproved: false,
    ));
    addUser(const AppUser(
      uid: 'admin',
      name: 'Zara Yousaf',
      email: 'admin@test.pk',
      phone: '03451234567',
      city: 'Peshawar',
      role: UserRole.admin,
    ));
    addUser(const AppUser(
      uid: 'banned',
      name: 'Omar Farooq',
      email: 'omar@test.pk',
      phone: '03011234567',
      city: 'Karachi',
      role: UserRole.customer,
      isActive: false,
    ));

    categories.addAll(const [
      ServiceCategory(id: 'cat-ac', name: 'AC service', iconKey: 'ac'),
      ServiceCategory(id: 'cat-cleaning', name: 'Cleaning', iconKey: 'cleaning'),
      ServiceCategory(id: 'cat-el', name: 'Electrical', iconKey: 'electrical'),
      ServiceCategory(id: 'cat-paint', name: 'Painting', iconKey: 'painting'),
      ServiceCategory(id: 'cat-pl', name: 'Plumbing', iconKey: 'plumbing'),
    ]);

    ServiceListing service(String id, String provider, String providerName,
            String cat, String catName, String key, String title, num price,
            String city,
            {bool active = true}) =>
        ServiceListing(
          id: id,
          providerId: provider,
          providerName: providerName,
          categoryId: cat,
          categoryName: catName,
          categoryIconKey: key,
          title: title,
          description:
              'Fast, tidy and reliable. I bring my own tools and explain the '
              'work before starting. Spare parts are charged separately.',
          price: price,
          city: city,
          isActive: active,
          createdAt: DateTime(2026, 11, 30),
        );

    services.addAll([
      service('s-fan', 'pro', 'Ali Khan', 'cat-el', 'Electrical', 'electrical',
          'Ceiling fan installation', 1200, 'Peshawar'),
      service('s-wiring', 'pro', 'Ali Khan', 'cat-el', 'Electrical', 'electrical',
          'House wiring repair and fault finding', 2500, 'Peshawar'),
      service('s-tap', 'pro2', 'Bilal Ahmed', 'cat-pl', 'Plumbing', 'plumbing',
          'Leaking tap & pipe fix', 900, 'Islamabad'),
      service('s-ac', 'pro2', 'Bilal Ahmed', 'cat-ac', 'AC service', 'ac',
          'Split AC deep cleaning', 3500, 'Peshawar'),
      service('s-old', 'pro', 'Ali Khan', 'cat-paint', 'Painting', 'painting',
          'Room painting', 8000, 'Peshawar',
          active: false),
    ]);

    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    Booking booking(String id, String serviceId, String title, String key,
            BookingStatus status, DateTime when,
            {String notes = ''}) =>
        Booking(
          id: id,
          serviceId: serviceId,
          serviceTitle: title,
          categoryIconKey: key,
          customerId: 'cust',
          customerName: 'Ayesha Malik',
          providerId: 'pro',
          providerName: 'Ali Khan',
          scheduledAt: when,
          address: 'House 12, Street 4, University Town, Peshawar',
          notes: notes,
          price: services.firstWhere((s) => s.id == serviceId).price,
          status: status,
        );

    bookings.addAll([
      booking('k7p2m9xq', 's-fan', 'Ceiling fan installation', 'electrical',
          BookingStatus.pending, day.add(const Duration(days: 2, hours: 11)),
          notes: 'Two fans in the lounge.'),
      booking('a4t8w1nz', 's-wiring', 'House wiring repair and fault finding',
          'electrical', BookingStatus.accepted,
          day.add(const Duration(days: 1, hours: 15))),
      booking('d9c3v6hb', 's-fan', 'Ceiling fan installation', 'electrical',
          BookingStatus.completed, day.subtract(const Duration(days: 6))),
      booking('x2r5j8ye', 's-fan', 'Ceiling fan installation', 'electrical',
          BookingStatus.cancelled, day.subtract(const Duration(days: 10))),
    ]);
  }
}

/// Onboarding flag kept in memory.
class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({this.isCompleted = true});

  @override
  bool isCompleted;

  @override
  Future<void> markCompleted() async => isCompleted = true;
}
