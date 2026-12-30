import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider)),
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

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = null;
  }
}

final authStateProvider = NotifierProvider<AuthNotifier, UserEntity?>(
  AuthNotifier.new,
);
