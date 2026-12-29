import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// A user-presentable error raised by the data layer.
///
/// The presentation layer only ever shows [message]; it never needs to know
/// about Firebase-specific exception types.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  /// Translates any thrown object into an [AppException] with a friendly text.
  factory AppException.from(Object error) {
    if (error is AppException) return error;
    // Domain use cases throw ArgumentError for business-rule violations.
    if (error is ArgumentError) {
      return AppException(error.message?.toString() ?? 'Invalid input.');
    }
    if (error is FirebaseAuthException) {
      return AppException(_authMessage(error.code));
    }
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return const AppException(
          'You do not have permission to do that. Check the Firestore rules.',
        );
      }
      if (error.code == 'unavailable') {
        return const AppException(
          'Network unavailable. Please check your connection.',
        );
      }
      return AppException(error.message ?? 'Something went wrong.');
    }
    return const AppException('Something went wrong. Please try again.');
  }

  static String _authMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'network-request-failed':
        return 'Network unavailable. Please check your connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase.';
      default:
        return 'Authentication failed ($code).';
    }
  }

  @override
  String toString() => message;
}

/// Reads a Firestore [Timestamp] (or null) as a [DateTime].
DateTime? readDate(Object? value) =>
    value is Timestamp ? value.toDate() : null;
