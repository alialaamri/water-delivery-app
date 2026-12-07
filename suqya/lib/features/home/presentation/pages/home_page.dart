// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/core/theme/app_colors.dart';
import 'package:suqya/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:suqya/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'package:suqya/features/home/domain/entities/weather_entity.dart';
import 'package:suqya/features/home/presentation/cubit/home_cubit.dart';
import 'package:suqya/features/home/presentation/cubit/home_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;
  final int _initialPage = 3000; // Start at a multiple of 3 for infinite scrolling
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().fetchHomeData();
    _pageController = PageController(initialPage: _initialPage);
    _currentPage = _initialPage;
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_pageController.hasClients) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 600),
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Themed background
      body: SafeArea(
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading || state is HomeInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is HomeError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 60, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(state.message, style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<HomeCubit>().fetchHomeData(),
                      child: const Text('إعادة المحاولة'),
                    )
                  ],
                ),
              );
            } else if (state is HomeLoaded) {
              return RefreshIndicator(
                onRefresh: () => context.read<HomeCubit>().fetchHomeData(),
                child: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      pinned: false,
                      floating: true,
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      elevation: 0,
                      title: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2196F3), Color(0xFF03A9F4)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'app_name'.tr(),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).brightness == Brightness.dark ? AppColors.textDark : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        Container(
                          margin: const EdgeInsetsDirectional.only(start: 16, end: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark ? AppColors.surfaceDark : Colors.white,
                            shape: BoxShape.circle,
                            border: Theme.of(context).brightness == Brightness.dark
                                ? Border.all(color: AppColors.borderDark.withOpacity(0.6))
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.black.withOpacity(0.2)
                                    : Colors.grey.withOpacity(0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.notifications_none_rounded,
                            color: Theme.of(context).brightness == Brightness.dark ? AppColors.textDark : Colors.black87,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          _buildCarousel(state.weather),
                          _buildDots(),
                          _buildSearchBar(context, state),
                          _buildFilterChips(context, state),
                          _buildRecentSearches(context, state),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                'available_truck_drivers'.tr(),
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).brightness == Brightness.dark ? AppColors.textDark : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return _buildDriverCard(context, state.filteredDrivers[index]);
                        },
                        childCount: state.filteredDrivers.length,
                      ),
                    ),
                    const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildCarousel(WeatherEntity weather) {
    return SizedBox(
      height: 180,
      child: PageView.builder(
        controller: _pageController,
        itemCount: 10000,
        onPageChanged: (index) {
          setState(() {
            _currentPage = index;
          });
        },
        itemBuilder: (context, index) {
          final realIndex = index % 3;
          if (realIndex == 0) return _buildWeatherCard(weather);
          if (realIndex == 1) return _buildPromoCard();
          return _buildOfferCard();
        },
      ),
    );
  }

  Widget _buildDots() {
    final realIndex = _currentPage % 3;
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          3,
          (index) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4.0),
            height: 8,
            width: realIndex == index ? 24 : 8,
            decoration: BoxDecoration(
              color: realIndex == index ? const Color(0xFF2196F3) : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherCard(WeatherEntity weather) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2196F3), Color(0xFF0D47A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('weather_today'.tr(), style: const TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 8),
              Text(
                '${weather.temperature.toStringAsFixed(1)}°C',
                style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                weather.description,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
          Icon(
            _getWeatherIcon(weather.iconCode),
            size: 70,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('water_quality_title'.tr(), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('water_quality_desc'.tr(), style: const TextStyle(color: Colors.white70, fontSize: 15)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: const Icon(Icons.verified_user_outlined, size: 48, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('promo_title'.tr(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('promo_desc'.tr(), style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: const Icon(Icons.local_offer_rounded, size: 48, color: Colors.white),
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String iconCode) {
    if (iconCode.contains('d')) return Icons.wb_sunny_rounded;
    if (iconCode.contains('n')) return Icons.nights_stay_rounded;
    return Icons.cloud_rounded;
  }

  Widget _buildDriverCard(BuildContext context, DriverEntity driver) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: AppColors.borderDark.withOpacity(0.5)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.25) : Colors.grey.withOpacity(0.12),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.pushNamed(context, '/driver-details', arguments: driver);
          },
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2196F3), Color(0xFF03A9F4)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.blue.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: const Icon(Icons.person_rounded, color: Colors.white, size: 40),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        driver.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: isDark ? AppColors.textDark : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        driver.truckSize.tr(),
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.textSecondaryDark : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                              const SizedBox(width: 4),
                              Text(
                                '${driver.rating}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? AppColors.textSecondaryDark : Colors.black54,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: driver.isAvailable
                                  ? (isDark ? Colors.green.withOpacity(0.2) : Colors.green.withOpacity(0.1))
                                  : (isDark ? Colors.red.withOpacity(0.2) : Colors.red.withOpacity(0.1)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  driver.isAvailable ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                  color: driver.isAvailable ? Colors.greenAccent : Colors.redAccent,
                                  size: 12,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  driver.isAvailable ? 'filter_available'.tr() : 'filter_busy'.tr(),
                                  style: TextStyle(
                                    color: driver.isAvailable ? (isDark ? Colors.greenAccent : Colors.green) : Colors.redAccent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/driver-details', arguments: driver);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Text('book_truck'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Positioned.directional(
            textDirection: Directionality.of(context),
            top: 8,
            start: 8,
            child: BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (context, favState) {
                final isFav = context.read<FavoritesCubit>().isFavorite(driver.id);
                return InkWell(
                  onTap: () {
                    context.read<FavoritesCubit>().toggleFavorite(driver.id);
                  },
                  borderRadius: BorderRadius.circular(50),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      shape: BoxShape.circle,
                      border: isDark ? Border.all(color: AppColors.borderDark.withOpacity(0.6)) : null,
                      boxShadow: [
                        BoxShadow(
                          color: isDark ? Colors.black.withOpacity(0.25) : Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      isFav ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                      color: isFav ? Colors.redAccent : (isDark ? AppColors.textSecondaryDark : Colors.grey),
                      size: 20,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    ),
  );
}

  Widget _buildSearchBar(BuildContext context, HomeLoaded state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: TextFormField(
        controller: _searchController,
        onChanged: (value) => context.read<HomeCubit>().searchDrivers(value),
        onFieldSubmitted: (value) => context.read<HomeCubit>().saveSearchQuery(value),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'search_truck_driver'.tr(),
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchController.clear();
                    context.read<HomeCubit>().searchDrivers('');
                    FocusScope.of(context).unfocus();
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, HomeLoaded state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        children: [
          _buildChoiceChip(context, state, 'filter_all'.tr(), 'all'),
          const SizedBox(width: 8),
          _buildChoiceChip(context, state, 'filter_available'.tr(), 'available'),
          const SizedBox(width: 8),
          _buildChoiceChip(context, state, 'filter_busy'.tr(), 'busy'),
        ],
      ),
    );
  }

  Widget _buildChoiceChip(BuildContext context, HomeLoaded state, String label, String value) {
    final isSelected = state.selectedFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          context.read<HomeCubit>().setFilter(value);
        }
      },
      selectedColor: const Color(0xFF2196F3).withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF2196F3) : (Theme.of(context).brightness == Brightness.dark ? AppColors.textDark : Colors.black87),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildRecentSearches(BuildContext context, HomeLoaded state) {
    if (state.recentSearches.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'search_history'.tr(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark ? AppColors.textSecondaryDark : Colors.grey.shade600,
                ),
              ),
              TextButton(
                onPressed: () => context.read<HomeCubit>().clearSearchHistory(),
                child: Text('clear_history'.tr(), style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          Wrap(
            spacing: 8.0,
            runSpacing: 4.0,
            children: state.recentSearches.map((query) {
              return ActionChip(
                label: Text(query, style: const TextStyle(fontSize: 12)),
                onPressed: () {
                  _searchController.text = query;
                  context.read<HomeCubit>().searchDrivers(query);
                },
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.surfaceDark : Colors.grey.shade100,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
