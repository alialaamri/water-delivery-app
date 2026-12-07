// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:equatable/equatable.dart';

class LanguageState extends Equatable {
  final String languageCode;

  const LanguageState({required this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}
