// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  final Box languageBox;

  LanguageCubit({required this.languageBox}) : super(LanguageState(languageCode: languageBox.get('language', defaultValue: 'ar')));

  void changeLanguage(String languageCode) {
    languageBox.put('language', languageCode);
    emit(LanguageState(languageCode: languageCode));
  }
}
