// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  static const String _favoritesBoxName = 'favoritesBox';
  static const String _favoritesKey = 'favoriteDriverIds';

  FavoritesCubit() : super(FavoritesInitial()) {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final box = await Hive.openBox(_favoritesBoxName);
    final List<String> favorites = box.get(_favoritesKey, defaultValue: <String>[])?.cast<String>() ?? [];
    emit(FavoritesLoaded(favoriteDriverIds: favorites));
  }

  Future<void> toggleFavorite(String driverId) async {
    if (state is FavoritesLoaded) {
      final currentFavorites = List<String>.from((state as FavoritesLoaded).favoriteDriverIds);
      
      if (currentFavorites.contains(driverId)) {
        currentFavorites.remove(driverId);
      } else {
        currentFavorites.add(driverId);
      }

      emit(FavoritesLoaded(favoriteDriverIds: currentFavorites));
      
      final box = await Hive.openBox(_favoritesBoxName);
      await box.put(_favoritesKey, currentFavorites);
    }
  }

  bool isFavorite(String driverId) {
    if (state is FavoritesLoaded) {
      return (state as FavoritesLoaded).favoriteDriverIds.contains(driverId);
    }
    return false;
  }
}
