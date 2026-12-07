// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';

abstract class CartRepository {
  Future<Either<Failure, List<DriverEntity>>> getCartItems();
  Future<Either<Failure, void>> addDriverToCart(DriverEntity driver);
  Future<Either<Failure, void>> removeDriverFromCart(DriverEntity driver);
  Future<Either<Failure, void>> clearCart();
}
