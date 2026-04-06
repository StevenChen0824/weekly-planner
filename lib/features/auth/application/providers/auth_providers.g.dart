// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$authRepositoryHash() => r'5c42f6c9ee3a9d9ce8a64a0db14fc74188eb6580';

/// Provides the [AuthRepository] implementation.
///
/// Copied from [authRepository].
@ProviderFor(authRepository)
final authRepositoryProvider = Provider<AuthRepository>.internal(
  authRepository,
  name: r'authRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$authRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AuthRepositoryRef = ProviderRef<AuthRepository>;
String _$currentUserHash() => r'ff0364cb527349e21ec24706a2255e490dcf5bf7';

/// Ensures a valid auth session on app startup.
///
/// - On first launch: creates an anonymous Supabase session.
/// - On subsequent launches: rehydrates the existing session from secure storage.
///
/// The App widget (Auth Gate) watches this provider:
/// - loading → shows LoadingView
/// - error   → shows ErrorView
/// - data    → renders the main MaterialApp.router
///
/// Copied from [CurrentUser].
@ProviderFor(CurrentUser)
final currentUserProvider =
    AsyncNotifierProvider<CurrentUser, AppUser>.internal(
  CurrentUser.new,
  name: r'currentUserProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$currentUserHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$CurrentUser = AsyncNotifier<AppUser>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
