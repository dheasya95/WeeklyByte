import '../entities/user_entity.dart';

abstract interface class AuthRepository {
  UserEntity? get currentUser;

  Future<UserEntity> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();
}
