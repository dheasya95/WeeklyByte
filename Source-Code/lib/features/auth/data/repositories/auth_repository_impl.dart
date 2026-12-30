import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;
  UserEntity? _currentUser;

  @override
  UserEntity? get currentUser => _currentUser;

  @override
  Future<UserEntity> signIn({
    required String email,
    required String password,
  }) async {
    final session = await _remoteDataSource.signIn(
      email: email,
      password: password,
    );
    await _tokenStorage.saveToken(session.accessToken);
    _currentUser = session.user;
    return session.user;
  }

  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
    String role = 'customer',
  }) async {
    final session = await _remoteDataSource.register(
      name: name,
      email: email,
      password: password,
      role: role,
    );
    await _tokenStorage.saveToken(session.accessToken);
    _currentUser = session.user;
    return session.user;
  }

  @override
  Future<UserEntity?> restoreSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) return null;
    try {
      final user = await _remoteDataSource.fetchCurrentUser(token);
      _currentUser = user;
      return user;
    } catch (_) {
      await _tokenStorage.clearToken();
      _currentUser = null;
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    await _tokenStorage.clearToken();
    _currentUser = null;
  }
}
