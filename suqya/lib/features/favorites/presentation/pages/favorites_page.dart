// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/core/theme/app_colors.dart';
import 'package:suqya/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:suqya/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:suqya/features/home/presentation/cubit/home_cubit.dart';
import 'package:suqya/features/home/presentation/cubit/home_state.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'favorites'.tr(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textDark : Colors.black87,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, favState) {
          if (favState is FavoritesLoaded) {
            final favoriteIds = favState.favoriteDriverIds;

            if (favoriteIds.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 80,
                      color: isDark ? AppColors.borderDark : Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'لا يوجد سائقين في المفضلة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textSecondaryDark : Colors.black54,
                      ),
                    ),
                  ],
                ),
              );
            }

            return BlocBuilder<HomeCubit, HomeState>(
              builder: (context, homeState) {
                if (homeState is HomeLoaded) {
                  final favoriteDrivers = homeState.drivers.where((driver) => favoriteIds.contains(driver.id)).toList();

                  if (favoriteDrivers.isEmpty) {
                    return Center(
                      child: Text(
                        'لا يوجد بيانات مطابقة',
                        style: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : Colors.black54,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: favoriteDrivers.length,
                    itemBuilder: (context, index) {
                      return _buildDriverCard(context, favoriteDrivers[index], isDark);
                    },
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildDriverCard(BuildContext context, DriverEntity driver, bool isDark) {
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
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2196F3), Color(0xFF03A9F4)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(color: Colors.blue.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: const Icon(Icons.person_rounded, color: Colors.white, size: 36),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driver.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                          color: isDark ? AppColors.textDark : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 22),
                          const SizedBox(width: 4),
                          Text(
                            '${driver.rating}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.textSecondaryDark : Colors.black54,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: driver.isAvailable
                                  ? (isDark ? Colors.green.withOpacity(0.2) : Colors.green.withOpacity(0.1))
                                  : (isDark ? Colors.red.withOpacity(0.2) : Colors.red.withOpacity(0.1)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  driver.isAvailable ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                  color: driver.isAvailable ? Colors.greenAccent : Colors.redAccent,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  driver.isAvailable ? 'متاح' : 'مشغول',
                                  style: TextStyle(
                                    color: driver.isAvailable ? (isDark ? Colors.greenAccent : Colors.green) : Colors.redAccent,
                                    fontSize: 12,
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
                BlocBuilder<FavoritesCubit, FavoritesState>(
                  builder: (context, favState) {
                    final isFav = context.read<FavoritesCubit>().isFavorite(driver.id);
                    return IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                        color: isFav ? Colors.redAccent : (isDark ? AppColors.textSecondaryDark : Colors.grey),
                        size: 28,
                      ),
                      onPressed: () {
                        context.read<FavoritesCubit>().toggleFavorite(driver.id);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
