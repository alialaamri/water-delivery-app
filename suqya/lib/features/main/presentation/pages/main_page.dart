// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:suqya/core/theme/app_colors.dart';
import 'package:suqya/features/cart/presentation/pages/cart_page.dart';
import 'package:suqya/features/favorites/presentation/pages/favorites_page.dart';
import 'package:suqya/features/home/presentation/pages/home_page.dart';
import 'package:suqya/features/profile/presentation/pages/profile_page.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/injection_container.dart';
import 'package:suqya/features/profile/presentation/cubit/profile_cubit.dart' as suqya_profile;

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const FavoritesPage(),
    const CartPage(),
    BlocProvider(
      create: (_) => sl<suqya_profile.ProfileCubit>(),
      child: const ProfilePage(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          border: isDark ? const Border(top: BorderSide(color: AppColors.borderDark, width: 1)) : null,
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.35) : Colors.grey.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF2196F3),
            unselectedItemColor: isDark ? AppColors.textSecondaryDark : Colors.grey.shade400,
            showUnselectedLabels: true,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
            elevation: 0,
            items: [
              BottomNavigationBarItem(
                icon: const Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.home_outlined)),
                activeIcon: const Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.home_rounded)),
                label: 'home'.tr(),
              ),
              BottomNavigationBarItem(
                icon: const Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.favorite_outline_rounded)),
                activeIcon: const Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.favorite_rounded)),
                label: 'favorites'.tr(),
              ),
              BottomNavigationBarItem(
                icon: const Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.shopping_cart_outlined)),
                activeIcon: const Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.shopping_cart_rounded)),
                label: 'cart'.tr(),
              ),
              BottomNavigationBarItem(
                icon: const Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.person_outline_rounded)),
                activeIcon: const Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.person_rounded)),
                label: 'profile'.tr(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
