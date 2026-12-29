import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_usecases.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

/// Holds the session state and exposes the auth actions to the UI.
///
/// The router listens to this notifier to decide where the user belongs
/// (welcome flow vs. customer / provider / admin area).
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required WatchSession watchSession,
    required this._signIn,
    required this._registerUser,
    required this._signOut,
    required this._updateProfile,
  }) {
    _subscription = watchSession().listen(_onUser, onError: _onError);
  }

  final SignIn _signIn;
  final RegisterUser _registerUser;
  final SignOut _signOut;
  final UpdateProfile _updateProfile;
  late final StreamSubscription<AppUser?> _subscription;

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  bool _busy = false;
  String? _error;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get isBusy => _busy;
  String? get error => _error;

  Future<void> _onUser(AppUser? user) async {
    if (user != null && !user.isActive) {
      // Suspended accounts are signed out straight away.
      _error = 'Your account has been suspended. Contact support.';
      await _signOut();
      return;
    }
    _user = user;
    _status =
        user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
    notifyListeners();
  }

  void _onError(Object error) {
    _error = AppException.from(error).message;
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  /// Returns `true` on success; otherwise [error] holds the reason.
  Future<bool> signIn(String email, String password) =>
      _run(() => _signIn(email: email, password: password));

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required UserRole role,
  }) =>
      _run(() => _registerUser(
            name: name,
            email: email,
            phone: phone,
            password: password,
            city: city,
            role: role,
          ));

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String city,
  }) {
    final uid = _user?.uid;
    if (uid == null) return Future.value(false);
    return _run(() => _updateProfile(
          uid: uid,
          name: name,
          phone: phone,
          city: city,
        ));
  }

  Future<void> signOut() async {
    await _run(_signOut.call);
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      _error = AppException.from(error).message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
