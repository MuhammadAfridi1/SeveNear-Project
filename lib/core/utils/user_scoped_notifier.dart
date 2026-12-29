import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../features/auth/domain/entities/app_user.dart';
import '../errors/app_exception.dart';

/// Base class for notifiers whose data depends on the signed-in user.
///
/// [bind] is called every time the session changes (via `ProxyProvider`).
/// It is idempotent per user id: subscriptions are only (re)created when the
/// user actually changes, and are cancelled on sign-out.
abstract class UserScopedNotifier extends ChangeNotifier {
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  String? _boundUid;
  bool _disposed = false;

  /// Subscribes to the data this notifier needs for [user].
  @protected
  void onBind(AppUser user);

  /// Clears cached data after sign-out / user switch (do not notify here).
  @protected
  void onReset();

  void bind(AppUser? user) {
    if (user?.uid == _boundUid) return;
    _cancelAll();
    onReset();
    _boundUid = user?.uid;
    if (user != null) onBind(user);
  }

  /// Registers a subscription that is cancelled automatically on unbind.
  @protected
  void track(StreamSubscription<dynamic> subscription) =>
      _subscriptions.add(subscription);

  /// Runs [action] and returns an error message, or `null` on success.
  @protected
  Future<String?> guard(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (error) {
      return AppException.from(error).message;
    }
  }

  void _cancelAll() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelAll();
    super.dispose();
  }
}
