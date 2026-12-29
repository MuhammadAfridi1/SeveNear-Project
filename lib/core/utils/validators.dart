import '../constants/app_constants.dart';

/// Reusable form-field validators. Each returns an error text or `null`.
class Validators {
  Validators._();

  static String? required(String? value, [String label = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required';
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < AppConstants.minPasswordLength) {
      return 'Use at least ${AppConstants.minPasswordLength} characters';
    }
    return null;
  }

  /// Accepts Pakistani style numbers such as `0300 1234567` or `+923001234567`.
  static String? phone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (digits.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^(\+92|0)?3\d{9}$').hasMatch(digits)) {
      return 'Enter a valid number, e.g. 03XX XXXXXXX';
    }
    return null;
  }

  static String? positiveNumber(String? value, [String label = 'Value']) {
    final number = num.tryParse((value ?? '').trim());
    if (number == null || number <= 0) return '$label must be greater than 0';
    return null;
  }
}
