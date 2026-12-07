// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'package:suqya/features/home/domain/repositories/home_repository.dart';

class GetDriversUseCase {
  final HomeRepository repository;

  GetDriversUseCase(this.repository);

  Future<Either<Failure, List<DriverEntity>>> call() async {
    return await repository.getDrivers();
  }
}
