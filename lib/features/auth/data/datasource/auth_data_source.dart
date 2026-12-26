import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/services/firebase_service.dart';

class AuthDataSource {
  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return FirebaseService.auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return FirebaseService.auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() {
    return FirebaseService.auth.signOut();
  }
}
