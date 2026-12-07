// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/features/home/domain/usecases/get_drivers_usecase.dart';
import 'package:suqya/features/home/domain/usecases/get_weather_usecase.dart';
import 'package:suqya/features/home/data/datasources/search_local_data_source.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final GetWeatherUseCase getWeatherUseCase;
  final GetDriversUseCase getDriversUseCase;
  final SearchLocalDataSource searchLocalDataSource;
  
  String _currentQuery = '';

  HomeCubit({
    required this.getWeatherUseCase,
    required this.getDriversUseCase,
    required this.searchLocalDataSource,
  }) : super(HomeInitial());

  Future<void> fetchHomeData() async {
    emit(HomeLoading());
    
    final weatherResult = await getWeatherUseCase();
    final driversResult = await getDriversUseCase();

    weatherResult.fold(
      (failure) => emit(HomeError(message: failure.message)),
      (weather) {
        driversResult.fold(
          (failure) => emit(HomeError(message: failure.message)),
          (drivers) {
            final recentSearches = searchLocalDataSource.getRecentSearches();
            emit(HomeLoaded(
              weather: weather, 
              drivers: drivers, 
              filteredDrivers: drivers,
              recentSearches: recentSearches,
            ));
          },
        );
      },
    );
  }

  void searchDrivers(String query) {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      _currentQuery = query;

      final recentSearches = searchLocalDataSource.getRecentSearches();
      _applyFilters(currentState, query, currentState.selectedFilter, recentSearches);
    }
  }

  void saveSearchQuery(String query) async {
    if (query.isNotEmpty) {
      await searchLocalDataSource.saveSearchQuery(query);
      if (state is HomeLoaded) {
        final currentState = state as HomeLoaded;
        final recentSearches = searchLocalDataSource.getRecentSearches();
        emit(currentState.copyWith(recentSearches: recentSearches));
      }
    }
  }

  void setFilter(String filterType) {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      _applyFilters(currentState, _currentQuery, filterType, currentState.recentSearches);
    }
  }

  void _applyFilters(HomeLoaded currentState, String query, String filterType, List<String> recentSearches) {
    List<dynamic> filtered = currentState.drivers;

    // 1. Filter by Name (Search Query)
    if (query.isNotEmpty) {
      filtered = filtered.where((driver) => driver.name.toLowerCase().contains(query.toLowerCase())).toList();
    }

    // 2. Filter by Status (Filter Chips)
    if (filterType == 'available') {
      filtered = filtered.where((driver) => driver.isAvailable).toList();
    } else if (filterType == 'busy') {
      filtered = filtered.where((driver) => !driver.isAvailable).toList();
    }

    emit(currentState.copyWith(
      filteredDrivers: List.from(filtered),
      recentSearches: recentSearches,
      selectedFilter: filterType,
    ));
  }

  Future<void> clearSearchHistory() async {
    await searchLocalDataSource.clearSearches();
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      emit(currentState.copyWith(recentSearches: []));
    }
  }

  void updateDriverRating(String driverId, double newRating) {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      
      final updatedDrivers = currentState.drivers.map((driver) {
        if (driver is DriverEntity && driver.id == driverId) {
          return DriverEntity(
            id: driver.id,
            name: driver.name,
            phone: driver.phone,
            rating: newRating,
            isAvailable: driver.isAvailable,
            truckSize: driver.truckSize,
            price: driver.price,
          );
        }
        return driver;
      }).toList();

      final updatedFiltered = currentState.filteredDrivers.map((driver) {
        if (driver is DriverEntity && driver.id == driverId) {
          return DriverEntity(
            id: driver.id,
            name: driver.name,
            phone: driver.phone,
            rating: newRating,
            isAvailable: driver.isAvailable,
            truckSize: driver.truckSize,
            price: driver.price,
          );
        }
        return driver;
      }).toList();

      emit(currentState.copyWith(
        drivers: updatedDrivers,
        filteredDrivers: updatedFiltered,
      ));
    }
  }
}
