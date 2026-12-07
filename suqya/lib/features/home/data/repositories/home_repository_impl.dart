// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/home/data/datasources/home_remote_data_source.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'package:suqya/features/home/domain/entities/weather_entity.dart';
import 'package:suqya/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;

  HomeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, WeatherEntity>> getWeather() async {
    try {
      final weatherModel = await remoteDataSource.getWeather();
      return Right(weatherModel);
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء جلب الطقس'));
    }
  }

  @override
  Future<Either<Failure, List<DriverEntity>>> getDrivers() async {
    try {
      final driversList = await remoteDataSource.getDrivers();
      return Right(driversList);
    } catch (e) {
      return Left(ServerFailure('حدث خطأ أثناء جلب قائمة السائقين'));
    }
  }
}
