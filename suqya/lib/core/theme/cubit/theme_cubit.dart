// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  static const String _themeBoxName = 'theme_box';
  static const String _isDarkKey = 'is_dark_mode';

  ThemeCubit() : super(const ThemeInitial(ThemeMode.system)) {
    _loadTheme();
  }

  void _loadTheme() {
    final box = Hive.box(_themeBoxName);
    final isDark = box.get(_isDarkKey, defaultValue: false) as bool;
    emit(ThemeChanged(isDark ? ThemeMode.dark : ThemeMode.light));
  }

  Future<void> toggleTheme() async {
    final isDark = state.themeMode == ThemeMode.dark;
    final newMode = isDark ? ThemeMode.light : ThemeMode.dark;
    
    final box = Hive.box(_themeBoxName);
    await box.put(_isDarkKey, !isDark);
    
    emit(ThemeChanged(newMode));
  }
}
