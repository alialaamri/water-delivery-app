// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:suqya/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:suqya/features/profile/presentation/cubit/profile_cubit.dart' as suqya_profile;
import 'package:suqya/features/profile/domain/usecases/upload_profile_image_usecase.dart' as suqya_profile;
import 'package:suqya/features/profile/domain/usecases/update_profile_data_usecase.dart' as suqya_profile;
import 'package:suqya/features/profile/domain/repositories/profile_repository.dart' as suqya_profile;
import 'package:suqya/features/profile/data/repositories/profile_repository_impl.dart' as suqya_profile;
import 'package:suqya/features/profile/data/datasources/profile_remote_data_source.dart' as suqya_profile;

import 'package:suqya/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:suqya/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:suqya/features/auth/domain/repositories/auth_repository.dart';
import 'package:suqya/features/auth/domain/usecases/biometric_login_usecase.dart';
import 'package:suqya/features/auth/domain/usecases/facebook_login_usecase.dart';
import 'package:suqya/features/auth/domain/usecases/google_login_usecase.dart';
import 'package:suqya/features/auth/domain/usecases/login_usecase.dart';
import 'package:suqya/features/auth/domain/usecases/signup_usecase.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:suqya/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:suqya/core/theme/cubit/theme_cubit.dart';
import 'package:suqya/core/language/cubit/language_cubit.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:suqya/features/home/data/datasources/home_remote_data_source.dart';
import 'package:suqya/features/home/data/repositories/home_repository_impl.dart';
import 'package:suqya/features/home/domain/repositories/home_repository.dart';
import 'package:suqya/features/home/domain/usecases/get_drivers_usecase.dart';
import 'package:suqya/features/home/domain/usecases/get_weather_usecase.dart';
import 'package:suqya/features/home/presentation/cubit/home_cubit.dart';
import 'package:suqya/features/home/data/datasources/search_local_data_source.dart';
import 'package:suqya/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:suqya/features/cart/domain/repositories/cart_repository.dart';
import 'package:suqya/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:dio/dio.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Features - Auth
  // ... (Auth remains the same)
  sl.registerFactory(() => AuthCubit(
        loginUseCase: sl(),
        signUpUseCase: sl(),
        biometricLoginUseCase: sl(),
        googleLoginUseCase: sl(),
        facebookLoginUseCase: sl(),
        authRepository: sl(),
      ));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => BiometricLoginUseCase(sl()));
  sl.registerLazySingleton(() => GoogleLoginUseCase(sl()));
  sl.registerLazySingleton(() => FacebookLoginUseCase(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()));
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(firebaseAuth: sl(), googleSignIn: sl()));
  sl.registerLazySingleton<AuthLocalDataSource>(() => AuthLocalDataSourceImpl(localAuth: sl(), sharedPreferences: sl()));

  // Features - Home
  // Cubit
  sl.registerFactory(() => HomeCubit(
        getWeatherUseCase: sl(),
        getDriversUseCase: sl(),
        searchLocalDataSource: sl(),
      ));

  // Use Cases
  sl.registerLazySingleton(() => GetWeatherUseCase(sl()));
  sl.registerLazySingleton(() => GetDriversUseCase(sl()));

  // Repository
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remoteDataSource: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<SearchLocalDataSource>(
    () => SearchLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // Core
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Features - Cart
  sl.registerFactory(() => CartCubit(repository: sl()));
  sl.registerLazySingleton<CartRepository>(() => CartRepositoryImpl());

  // Features - Favorites
  sl.registerFactory(() => FavoritesCubit());
  
  // Core Theme
  sl.registerFactory(() => ThemeCubit());

  // Core Language
  final languageBox = await Hive.openBox('language_box');
  sl.registerFactory(() => LanguageCubit(languageBox: languageBox));

  // External
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);
  sl.registerLazySingleton(() => GoogleSignIn());
  sl.registerLazySingleton(() => LocalAuthentication());
  sl.registerLazySingleton(() => Dio());

  // Features - Profile
  sl.registerFactory(() => suqya_profile.ProfileCubit(
        uploadProfileImageUseCase: sl(),
        updateProfileDataUseCase: sl(),
        authCubit: sl(),
      ));
  sl.registerLazySingleton(() => suqya_profile.UploadProfileImageUseCase(sl()));
  sl.registerLazySingleton(() => suqya_profile.UpdateProfileDataUseCase(sl()));
  sl.registerLazySingleton<suqya_profile.ProfileRepository>(
      () => suqya_profile.ProfileRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<suqya_profile.ProfileRemoteDataSource>(
      () => suqya_profile.ProfileRemoteDataSourceImpl(
            firebaseAuth: sl(),
            firestore: sl(),
            firebaseStorage: sl(),
          ));
}
