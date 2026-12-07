// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:equatable/equatable.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'package:suqya/features/home/domain/entities/weather_entity.dart';

abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final WeatherEntity weather;
  final List<DriverEntity> drivers;
  final List<DriverEntity> filteredDrivers;
  final List<String> recentSearches;
  final String selectedFilter;

  const HomeLoaded({
    required this.weather,
    required this.drivers,
    required this.filteredDrivers,
    required this.recentSearches,
    this.selectedFilter = 'all', // 'all', 'available', 'busy'
  });

  HomeLoaded copyWith({
    WeatherEntity? weather,
    List<DriverEntity>? drivers,
    List<DriverEntity>? filteredDrivers,
    List<String>? recentSearches,
    String? selectedFilter,
  }) {
    return HomeLoaded(
      weather: weather ?? this.weather,
      drivers: drivers ?? this.drivers,
      filteredDrivers: filteredDrivers ?? this.filteredDrivers,
      recentSearches: recentSearches ?? this.recentSearches,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }

  @override
  List<Object?> get props => [weather, drivers, filteredDrivers, recentSearches, selectedFilter];
}

class HomeError extends HomeState {
  final String message;

  const HomeError({required this.message});

  @override
  List<Object?> get props => [message];
}
