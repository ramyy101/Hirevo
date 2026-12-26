import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_entity.dart';

class AuthModel extends AuthEntity {
  const AuthModel({required super.uid, required super.email});

  factory AuthModel.fromFirebaseUser(User user) {
    return AuthModel(uid: user.uid, email: user.email ?? '');
  }
}
