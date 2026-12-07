// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/home/domain/entities/weather_entity.dart';
import 'package:suqya/features/home/domain/repositories/home_repository.dart';

class GetWeatherUseCase {
  final HomeRepository repository;

  GetWeatherUseCase(this.repository);

  Future<Either<Failure, WeatherEntity>> call() async {
    return await repository.getWeather();
  }
}
