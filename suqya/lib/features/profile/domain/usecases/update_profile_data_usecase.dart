// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/auth/domain/entities/user_entity.dart';
import 'package:suqya/features/profile/domain/repositories/profile_repository.dart';

class UpdateProfileDataUseCase {
  final ProfileRepository repository;

  UpdateProfileDataUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call(String newName, String newPhone) {
    return repository.updateProfileData(newName, newPhone);
  }
}
