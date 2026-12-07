// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:suqya/features/home/domain/entities/driver_entity.dart';

class DriverModel extends DriverEntity {
  const DriverModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.rating,
    required super.isAvailable,
    required super.truckSize,
    required super.price,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      isAvailable: json['isAvailable'] ?? false,
      truckSize: json['truckSize'] ?? 'truck_medium',
      price: (json['price'] ?? 15000.0).toDouble(),
    );
  }
}
