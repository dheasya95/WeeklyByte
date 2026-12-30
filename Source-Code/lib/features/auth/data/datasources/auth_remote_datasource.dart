import '../../domain/entities/user_entity.dart';

/// Stub remote data source ready to be connected to the FastAPI `/auth` endpoints.
class AuthRemoteDataSource {
  UserEntity? _cachedUser;

  UserEntity? get currentUser => _cachedUser;

  Future<UserEntity> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final displayName = email.split('@').first;
    _cachedUser = UserEntity(
      id: 'local-user-1',
      name: displayName.isEmpty ? 'WeeklyByte User' : displayName,
      email: email,
    );
    return _cachedUser!;
  }

  Future<void> signOut() async {
    _cachedUser = null;
  }
}
