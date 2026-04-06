// Run: dart run build_runner build --delete-conflicting-outputs
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weekly_planner/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:weekly_planner/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:weekly_planner/features/auth/domain/entities/app_user.dart';
import 'package:weekly_planner/features/auth/domain/repositories/auth_repository.dart';

part 'auth_providers.g.dart';

/// Provides the [AuthRepository] implementation.
@Riverpod(keepAlive: true)
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl(AuthRemoteDatasource());
}

/// Ensures a valid auth session on app startup.
///
/// - On first launch: creates an anonymous Supabase session.
/// - On subsequent launches: rehydrates the existing session from secure storage.
///
/// The App widget (Auth Gate) watches this provider:
/// - loading → shows LoadingView
/// - error   → shows ErrorView
/// - data    → renders the main MaterialApp.router
@Riverpod(keepAlive: true)
class CurrentUser extends _$CurrentUser {
  @override
  Future<AppUser> build() async {
    return ref.read(authRepositoryProvider).ensureSession();
  }

  /// Force-refresh the session (e.g. after account upgrade).
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).ensureSession(),
    );
  }

  /// Signs out and clears the local session.
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    await ref.read(authRepositoryProvider).signOut();
    // Re-run build to create a new anonymous session.
    ref.invalidateSelf();
  }
}
