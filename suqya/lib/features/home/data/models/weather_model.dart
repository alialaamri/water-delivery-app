// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:suqya/features/home/domain/entities/weather_entity.dart';

class WeatherModel extends WeatherEntity {
  const WeatherModel({
    required super.temperature,
    required super.description,
    required super.iconCode,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] ?? {};
    final weatherList = json['weather'] as List? ?? [];
    final weather = weatherList.isNotEmpty ? weatherList[0] : {};

    return WeatherModel(
      temperature: (main['temp'] ?? 0.0).toDouble(),
      description: weather['description'] ?? 'غير متوفر',
      iconCode: weather['icon'] ?? '01d',
    );
  }
}
