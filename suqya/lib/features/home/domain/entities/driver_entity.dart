// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:equatable/equatable.dart';

class DriverEntity extends Equatable {
  final String id;
  final String name;
  final String phone;
  final double rating;
  final bool isAvailable;
  final String truckSize;
  final double price;

  const DriverEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.rating,
    required this.isAvailable,
    required this.truckSize,
    required this.price,
  });

  @override
  List<Object?> get props => [id, name, phone, rating, isAvailable, truckSize, price];
}
