// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/auth/domain/entities/user_entity.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserEntity>> uploadProfileImage(File imageFile);
  Future<Either<Failure, UserEntity>> updateProfileData(String newName, String newPhone);
}
