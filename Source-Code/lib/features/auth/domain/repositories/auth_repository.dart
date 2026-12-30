import '../entities/user_entity.dart';

abstract interface class AuthRepository {
  UserEntity? get currentUser;

  Future<UserEntity> signIn({
    required String email,
    required String password,
  });

  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
    String role = 'customer',
  });

  Future<UserEntity?> restoreSession();

  Future<void> signOut();
}
