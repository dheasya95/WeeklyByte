import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Convenience provider exposing the current signed-in user profile.
final profileUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authStateProvider);
});
