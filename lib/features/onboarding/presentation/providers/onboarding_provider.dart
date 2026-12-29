import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/repositories/onboarding_repository.dart';

/// Drives the start-up flow: a short branded splash, then (first run only)
/// the onboarding screens. The router listens to this notifier.
class OnboardingProvider extends ChangeNotifier {
  OnboardingProvider(
    this._repository, {
    Duration splashDuration = const Duration(milliseconds: 2200),
  }) : _completed = _repository.isCompleted {
    // Guarantees the splash is visible even when Firebase restores instantly.
    _timer = Timer(splashDuration, () {
      _splashDone = true;
      notifyListeners();
    });
  }

  final OnboardingRepository _repository;
  late final Timer _timer;
  bool _completed;
  bool _splashDone = false;

  bool get isCompleted => _completed;
  bool get splashDone => _splashDone;

  Future<void> complete() async {
    _completed = true;
    notifyListeners();
    await _repository.markCompleted();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
