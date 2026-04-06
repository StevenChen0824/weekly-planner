import 'package:weekly_planner/core/error/app_exception.dart';
import 'package:weekly_planner/core/services/logger_service.dart';
import 'package:weekly_planner/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:weekly_planner/features/auth/domain/entities/app_user.dart';
import 'package:weekly_planner/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._datasource);

  final AuthRemoteDatasource _datasource;

  @override
  Future<AppUser> ensureSession() async {
    try {
      return await _datasource.ensureAnonymousSession();
    } on AppException catch (e) {
      AppLogger.error('AuthRepository.ensureSession failed', e);
      rethrow;
    } catch (e, st) {
      AppLogger.error('AuthRepository.ensureSession unexpected error', e, st);
      throw AuthException(message: 'Unexpected error during authentication: $e');
    }
  }

  @override
  Stream<AppUser?> watchAuthState() => _datasource.watchAuthState();

  @override
  Future<void> signOut() async {
    try {
      await _datasource.signOut();
    } on AppException catch (e) {
      AppLogger.error('AuthRepository.signOut failed', e);
      rethrow;
    }
  }
}
