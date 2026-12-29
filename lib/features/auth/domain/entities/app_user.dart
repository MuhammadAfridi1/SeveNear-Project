/// The three roles supported by ServeNear.
///
/// Only [customer] and [provider] can be chosen at registration. The [admin]
/// role is assigned manually in Firestore and is never self-assignable.
enum UserRole {
  customer,
  provider,
  admin;

  String get label => switch (this) {
        UserRole.customer => 'Customer',
        UserRole.provider => 'Provider',
        UserRole.admin => 'Admin',
      };

  static UserRole parse(String? value) => UserRole.values.firstWhere(
        (role) => role.name == value,
        orElse: () => UserRole.customer,
      );
}

/// Account state shown to administrators.
enum AccountStatus { active, pending, suspended }

/// Domain entity describing a signed-in ServeNear user.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.role,
    this.isActive = true,
    this.isApproved = true,
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String city;
  final UserRole role;

  /// `false` when an administrator has suspended the account.
  final bool isActive;

  /// Providers must be approved by an admin before publishing services.
  final bool isApproved;
  final DateTime? createdAt;

  bool get isCustomer => role == UserRole.customer;
  bool get isProvider => role == UserRole.provider;
  bool get isAdmin => role == UserRole.admin;

  /// Whether this user is allowed to create services.
  bool get canPublishServices => isProvider && isApproved && isActive;

  AccountStatus get status {
    if (!isActive) return AccountStatus.suspended;
    if (isProvider && !isApproved) return AccountStatus.pending;
    return AccountStatus.active;
  }

  AppUser copyWith({String? name, String? phone, String? city}) => AppUser(
        uid: uid,
        name: name ?? this.name,
        email: email,
        phone: phone ?? this.phone,
        city: city ?? this.city,
        role: role,
        isActive: isActive,
        isApproved: isApproved,
        createdAt: createdAt,
      );
}
