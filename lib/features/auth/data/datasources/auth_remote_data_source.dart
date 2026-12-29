import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';

/// Talks to Firebase Auth and the `users` Firestore collection.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestorePaths.users);

  /// Follows the auth state and, for a signed-in user, their profile document.
  Stream<AppUser?> watchSession() {
    return _auth.authStateChanges().asyncExpand((firebaseUser) {
      if (firebaseUser == null) return Stream<AppUser?>.value(null);
      return _users.doc(firebaseUser.uid).snapshots().map(
            (doc) => doc.exists ? AppUserModel.fromDoc(doc) : null,
          );
    });
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required UserRole role,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    try {
      await _users.doc(uid).set(AppUserModel.toNewDoc(
            name: name,
            email: email,
            phone: phone,
            city: city,
            role: role,
          ));
      await credential.user!.updateDisplayName(name);
    } catch (_) {
      // Roll back the auth account so the user can retry registration.
      await credential.user!.delete();
      rethrow;
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String phone,
    required String city,
  }) {
    return _users.doc(uid).update({'name': name, 'phone': phone, 'city': city});
  }
}
