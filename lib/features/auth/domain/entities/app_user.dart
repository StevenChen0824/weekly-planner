// Run: dart run build_runner build --delete-conflicting-outputs
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

/// Authenticated user entity used across the application.
/// Does not mirror the DB `profiles` table — that mapping is done in the data layer.
@freezed
class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required bool isAnonymous,
    String? email,
    String? displayName,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);
}
