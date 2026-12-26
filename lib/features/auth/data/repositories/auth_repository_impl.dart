import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasource/auth_data_source.dart';
import '../models/auth_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  @override
  Future<AuthEntity> login({
    required String email,
    required String password,
  }) async {
    final userCredential = await dataSource.login(
      email: email,
      password: password,
    );

    final user = userCredential.user;

    if (user == null) {
      throw Exception('Login failed. User data was not returned.');
    }

    return AuthModel.fromFirebaseUser(user);
  }

  @override
  Future<AuthEntity> register({
    required String email,
    required String password,
  }) async {
    final userCredential = await dataSource.register(
      email: email,
      password: password,
    );

    final user = userCredential.user;

    if (user == null) {
      throw Exception('Registration failed. User data was not returned.');
    }

    return AuthModel.fromFirebaseUser(user);
  }

  @override
  Future<void> logout() {
    return dataSource.logout();
  }
}
