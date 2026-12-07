// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/auth/domain/entities/user_entity.dart';
import 'package:suqya/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:suqya/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, UserEntity>> uploadProfileImage(File imageFile) async {
    try {
      final user = await remoteDataSource.uploadProfileImage(imageFile);
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfileData(String newName, String newPhone) async {
    try {
      final user = await remoteDataSource.updateProfileData(newName, newPhone);
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
