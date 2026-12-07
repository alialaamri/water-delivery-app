// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'dart:convert';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suqya/features/auth/data/models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<bool> authenticateWithBiometrics();
  Future<void> cacheUser(UserModel userToCache);
  Future<UserModel?> getCachedUser();
  Future<void> clearCachedUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final LocalAuthentication localAuth;
  final SharedPreferences sharedPreferences;

  static const cachedUserKey = 'CACHED_USER';

  AuthLocalDataSourceImpl({required this.localAuth, required this.sharedPreferences});

  @override
  Future<bool> authenticateWithBiometrics() async {
    final bool canAuthenticateWithBiometrics = await localAuth.canCheckBiometrics;
    final bool canAuthenticate = canAuthenticateWithBiometrics || await localAuth.isDeviceSupported();

    if (canAuthenticate) {
      return await localAuth.authenticate(
        localizedReason: 'الرجاء التحقق من هويتك لتسجيل الدخول',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    }
    return false;
  }

  @override
  Future<void> cacheUser(UserModel userToCache) async {
    final userJson = json.encode(userToCache.toJson());
    await sharedPreferences.setString(cachedUserKey, userJson);
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final userString = sharedPreferences.getString(cachedUserKey);
    if (userString != null) {
      return UserModel.fromJson(json.decode(userString));
    }
    return null;
  }

  @override
  Future<void> clearCachedUser() async {
    await sharedPreferences.remove(cachedUserKey);
  }
}
