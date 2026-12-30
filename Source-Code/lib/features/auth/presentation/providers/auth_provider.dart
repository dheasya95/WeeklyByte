import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/token_storage.dart';
import '../../../../shared/providers/app_providers.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => TokenStorage(),
);

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(apiClient: ref.watch(apiClientProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(tokenStorageProvider),
  ),
);

class AuthNotifier extends Notifier<UserEntity?> {
  @override
  UserEntity? build() => ref.watch(authRepositoryProvider).currentUser;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = await ref.read(authRepositoryProvider).signIn(
          email: email,
          password: password,
        );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String role = 'customer',
  }) async {
    state = await ref.read(authRepositoryProvider).register(
          name: name,
          email: email,
          password: password,
          role: role,
        );
  }

  Future<void> restoreSession() async {
    state = await ref.read(authRepositoryProvider).restoreSession();
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = null;
  }
}

final authStateProvider = NotifierProvider<AuthNotifier, UserEntity?>(
  AuthNotifier.new,
);
