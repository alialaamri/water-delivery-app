// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:suqya/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:suqya/features/auth/domain/entities/user_entity.dart';
import 'package:suqya/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, UserEntity>> login({required String email, required String password}) async {
    try {
      final userModel = await remoteDataSource.login(email: email, password: password);
      await localDataSource.cacheUser(userModel);
      return Right(userModel);
    } on Exception catch (e) {
      return Left(ServerFailure(_handleFirebaseException(e)));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUp({required String name, required String email, required String password}) async {
    try {
      final userModel = await remoteDataSource.signUp(name: name, email: email, password: password);
      await localDataSource.cacheUser(userModel);
      return Right(userModel);
    } on Exception catch (e) {
      return Left(ServerFailure(_handleFirebaseException(e)));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithBiometrics() async {
    try {
      final isAuthenticated = await localDataSource.authenticateWithBiometrics();
      if (isAuthenticated) {
        final cachedUser = await localDataSource.getCachedUser();
        if (cachedUser != null) {
          return Right(cachedUser);
        } else {
          return const Left(AuthFailure('auth_error_user_not_found'));
        }
      } else {
        return const Left(AuthFailure('auth_error_biometrics_failed'));
      }
    } catch (e) {
      return Left(ServerFailure('auth_error_general'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithGoogle() async {
    try {
      final userModel = await remoteDataSource.loginWithGoogle();
      await localDataSource.cacheUser(userModel);
      return Right(userModel);
    } on Exception catch (e) {
      return Left(ServerFailure(_handleFirebaseException(e)));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithFacebook() async {
    try {
      final userModel = await remoteDataSource.loginWithFacebook();
      await localDataSource.cacheUser(userModel);
      return Right(userModel);
    } on Exception catch (e) {
      return Left(ServerFailure(_handleFirebaseException(e)));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      await localDataSource.clearCachedUser();
      return const Right(null);
    } on Exception catch (e) {
      return Left(ServerFailure(_handleFirebaseException(e)));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail({required String email}) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on Exception catch (e) {
      return Left(ServerFailure(_handleFirebaseException(e)));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final remoteUser = await remoteDataSource.getCurrentUser();
      if (remoteUser != null) {
        await localDataSource.cacheUser(remoteUser);
        return Right(remoteUser);
      }
      final localUser = await localDataSource.getCachedUser();
      return Right(localUser);
    } catch (e) {
      return const Left(ServerFailure('auth_error_general'));
    }
  }

  String _handleFirebaseException(Exception e) {
    if (e is FirebaseAuthException) {
      return _mapFirebaseAuthErrorToMessage(e.code);
    }
    return 'auth_error_general';
  }

  String _mapFirebaseAuthErrorToMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'auth_error_user_not_found';
      case 'wrong-password':
      case 'invalid-credential':
        return 'auth_error_wrong_password';
      case 'email-already-in-use':
        return 'auth_error_email_in_use';
      case 'invalid-email':
        return 'auth_error_invalid_email';
      case 'ERROR_ABORTED_BY_USER':
        return 'auth_error_aborted';
      default:
        return 'auth_error_general';
    }
  }
}
