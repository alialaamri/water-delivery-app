import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/auth/domain/entities/user_entity.dart';
import 'package:suqya/features/auth/domain/repositories/auth_repository.dart';

class BiometricLoginUseCase {
  final AuthRepository repository;

  BiometricLoginUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call() async {
    return await repository.loginWithBiometrics();
  }
}
