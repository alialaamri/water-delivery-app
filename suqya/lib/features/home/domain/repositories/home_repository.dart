// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'package:suqya/features/home/domain/entities/weather_entity.dart';

abstract class HomeRepository {
  Future<Either<Failure, WeatherEntity>> getWeather();
  Future<Either<Failure, List<DriverEntity>>> getDrivers();
}
