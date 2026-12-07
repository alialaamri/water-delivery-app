// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:dio/dio.dart';
import 'package:suqya/features/home/data/models/driver_model.dart';
import 'package:suqya/features/home/data/models/weather_model.dart';

abstract class HomeRemoteDataSource {
  Future<WeatherModel> getWeather();
  Future<List<DriverModel>> getDrivers();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final Dio dio;

  HomeRemoteDataSourceImpl({required this.dio});

  @override
  Future<WeatherModel> getWeather() async {
    try {
      final response = await dio.get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {
          'q': 'Sanaa,YE',
          'appid': 'YOUR_FREE_API_KEY_HERE',
          'units': 'metric',
          'lang': 'ar',
        },
      );
      if (response.statusCode == 200) {
        return WeatherModel.fromJson(response.data);
      } else {
        throw Exception('فشل في جلب الطقس');
      }
    } catch (e) {
      return const WeatherModel(
        temperature: 25.0, 
        description: 'غائم جزئياً', 
        iconCode: '02d',
      );
    }
  }

  @override
  Future<List<DriverModel>> getDrivers() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      const DriverModel(id: '1', name: 'أحمد صالح', phone: '770000001', rating: 4.8, isAvailable: true, truckSize: 'truck_small', price: 8000),
      const DriverModel(id: '2', name: 'محمد علي', phone: '770000002', rating: 4.5, isAvailable: false, truckSize: 'truck_medium', price: 15000),
      const DriverModel(id: '3', name: 'سعيد القحطاني', phone: '770000003', rating: 4.9, isAvailable: true, truckSize: 'truck_large', price: 25000),
      const DriverModel(id: '4', name: 'عبدالله حسن', phone: '770000004', rating: 4.2, isAvailable: true, truckSize: 'truck_small', price: 8000),
      const DriverModel(id: '5', name: 'ياسر الخولاني', phone: '770000005', rating: 4.7, isAvailable: false, truckSize: 'truck_large', price: 25000),
      const DriverModel(id: '6', name: 'عمر باوزير', phone: '770000006', rating: 4.1, isAvailable: true, truckSize: 'truck_medium', price: 15000),
      const DriverModel(id: '7', name: 'وليد الشامي', phone: '770000007', rating: 4.6, isAvailable: true, truckSize: 'truck_large', price: 25000),
      const DriverModel(id: '8', name: 'طارق الزبيري', phone: '770000008', rating: 4.0, isAvailable: false, truckSize: 'truck_small', price: 8000),
      const DriverModel(id: '9', name: 'خالد السقاف', phone: '770000009', rating: 4.9, isAvailable: true, truckSize: 'truck_medium', price: 15000),
      const DriverModel(id: '10', name: 'فارس المقطري', phone: '770000010', rating: 3.8, isAvailable: true, truckSize: 'truck_small', price: 8000),
      const DriverModel(id: '11', name: 'سامي القدسي', phone: '770000011', rating: 4.4, isAvailable: false, truckSize: 'truck_large', price: 25000),
      const DriverModel(id: '12', name: 'عبدالرحمن العنسي', phone: '770000012', rating: 4.3, isAvailable: true, truckSize: 'truck_medium', price: 15000),
      const DriverModel(id: '13', name: 'صالح اليافعي', phone: '770000013', rating: 4.8, isAvailable: true, truckSize: 'truck_small', price: 8000),
      const DriverModel(id: '14', name: 'نادر الصنعاني', phone: '770000014', rating: 4.5, isAvailable: false, truckSize: 'truck_large', price: 25000),
      const DriverModel(id: '15', name: 'باسم التعزي', phone: '770000015', rating: 4.2, isAvailable: true, truckSize: 'truck_medium', price: 15000),
      const DriverModel(id: '16', name: 'هيثم الدبعي', phone: '770000016', rating: 4.6, isAvailable: true, truckSize: 'truck_small', price: 8000),
      const DriverModel(id: '17', name: 'فهمي العديني', phone: '770000017', rating: 3.9, isAvailable: false, truckSize: 'truck_large', price: 25000),
      const DriverModel(id: '18', name: 'رامي الحاشدي', phone: '770000018', rating: 4.1, isAvailable: true, truckSize: 'truck_medium', price: 15000),
      const DriverModel(id: '19', name: 'جمال الصايدي', phone: '770000019', rating: 4.7, isAvailable: true, truckSize: 'truck_large', price: 25000),
      const DriverModel(id: '20', name: 'ماجد الماربي', phone: '770000020', rating: 4.9, isAvailable: false, truckSize: 'truck_small', price: 8000),
    ];
  }
}
