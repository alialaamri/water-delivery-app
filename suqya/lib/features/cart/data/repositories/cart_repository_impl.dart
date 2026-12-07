// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dartz/dartz.dart';
import 'package:suqya/core/errors/failures.dart';
import 'package:suqya/features/cart/domain/repositories/cart_repository.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';

class CartRepositoryImpl implements CartRepository {
  final List<DriverEntity> _cartItems = [];

  @override
  Future<Either<Failure, List<DriverEntity>>> getCartItems() async {
    return Right(List.from(_cartItems));
  }

  @override
  Future<Either<Failure, void>> addDriverToCart(DriverEntity driver) async {
    if (!_cartItems.contains(driver)) {
      _cartItems.add(driver);
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> removeDriverFromCart(DriverEntity driver) async {
    _cartItems.remove(driver);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    _cartItems.clear();
    return const Right(null);
  }
}
