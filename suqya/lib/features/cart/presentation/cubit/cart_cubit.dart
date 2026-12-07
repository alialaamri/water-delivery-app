// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/features/cart/domain/repositories/cart_repository.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository repository;

  CartCubit({required this.repository}) : super(CartInitial());

  Future<void> fetchCartItems() async {
    emit(CartLoading());
    final result = await repository.getCartItems();
    result.fold(
      (failure) => emit(CartError(message: failure.message)),
      (items) => emit(CartLoaded(items: items)),
    );
  }

  Future<void> addDriverToCart(DriverEntity driver) async {
    await repository.addDriverToCart(driver);
    fetchCartItems();
  }

  Future<void> removeDriverFromCart(DriverEntity driver) async {
    await repository.removeDriverFromCart(driver);
    fetchCartItems();
  }

  Future<void> clearCart() async {
    await repository.clearCart();
    fetchCartItems();
  }
}
