// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:shared_preferences/shared_preferences.dart';

abstract class SearchLocalDataSource {
  Future<void> saveSearchQuery(String query);
  List<String> getRecentSearches();
  Future<void> clearSearches();
}

class SearchLocalDataSourceImpl implements SearchLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _recentSearchesKey = 'recent_searches_key';

  SearchLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> saveSearchQuery(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    List<String> searches = getRecentSearches();
    
    // إزالة الكلمة إذا كانت موجودة مسبقاً لرفعها للأعلى
    searches.removeWhere((element) => element.toLowerCase() == cleanQuery.toLowerCase());
    
    // إضافة الكلمة في بداية القائمة
    searches.insert(0, cleanQuery);
    
    // الاحتفاظ بآخر 10 كلمات فقط لتجنب امتلاء الذاكرة
    if (searches.length > 10) {
      searches = searches.sublist(0, 10);
    }

    await sharedPreferences.setStringList(_recentSearchesKey, searches);
  }

  @override
  List<String> getRecentSearches() {
    return sharedPreferences.getStringList(_recentSearchesKey) ?? [];
  }

  @override
  Future<void> clearSearches() async {
    await sharedPreferences.remove(_recentSearchesKey);
  }
}
