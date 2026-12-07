import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login({required String email, required String password});
  Future<Either<Failure, UserEntity>> signUp({required String name, required String email, required String password});
  Future<Either<Failure, UserEntity>> loginWithBiometrics();
  Future<Either<Failure, UserEntity>> loginWithGoogle();
  Future<Either<Failure, UserEntity>> loginWithFacebook();
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, void>> sendPasswordResetEmail({required String email});
  Future<Either<Failure, UserEntity?>> getCurrentUser();
}
