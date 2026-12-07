// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:suqya/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:suqya/features/home/presentation/cubit/home_cubit.dart';
import 'package:suqya/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:suqya/core/theme/cubit/theme_cubit.dart';
import 'package:suqya/core/theme/cubit/theme_state.dart';
import 'package:suqya/core/language/cubit/language_cubit.dart';
import 'package:suqya/core/language/cubit/language_state.dart';
import 'package:suqya/core/routing/app_router.dart';
import 'package:suqya/core/routing/routes.dart';
import 'package:suqya/core/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'injection_container.dart' as di; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Firebase initialization error or already initialized
  }
  await EasyLocalization.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('theme_box');
  await di.init();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => di.sl<AuthCubit>()..checkCurrentUser()),
          BlocProvider(create: (context) => di.sl<FavoritesCubit>()),
          BlocProvider(create: (context) => di.sl<ThemeCubit>()),
          BlocProvider(create: (context) => di.sl<HomeCubit>()),
          BlocProvider(create: (context) => di.sl<CartCubit>()..fetchCartItems()),
          BlocProvider(create: (context) => di.sl<LanguageCubit>()),
        ],
        child: MyApp(appRouter: AppRouter()),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AppRouter appRouter;
  
  const MyApp({super.key, required this.appRouter});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // Standard mobile screen size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return BlocBuilder<LanguageCubit, LanguageState>(
              builder: (context, languageState) {
                // Keep easy_localization in sync if needed, but we drive locale via Cubit
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.locale.languageCode != languageState.languageCode) {
                    context.setLocale(Locale(languageState.languageCode));
                  }
                });
                
                return MaterialApp(
                  onGenerateTitle: (context) => 'app_name'.tr(),
                  debugShowCheckedModeBanner: false,
                  localizationsDelegates: context.localizationDelegates,
                  supportedLocales: context.supportedLocales,
                  locale: context.locale,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeState.themeMode,
                  onGenerateRoute: appRouter.generateRoute,
                  initialRoute: Routes.splash,
                );
              },
            );
          },
        );
      },
    );
  }
}
