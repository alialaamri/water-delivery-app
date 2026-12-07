import 'package:flutter/material.dart';
import 'routes.dart';
import 'package:suqya/features/splash/presentation/pages/splash_page.dart';
import 'package:suqya/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:suqya/features/auth/presentation/pages/login_page.dart';
import 'package:suqya/features/auth/presentation/pages/signup_page.dart';
import 'package:suqya/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:suqya/features/auth/presentation/pages/otp_verification_page.dart';
import 'package:suqya/features/main/presentation/pages/main_page.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'package:suqya/features/home/presentation/pages/driver_details_page.dart';
import 'package:suqya/features/cart/presentation/pages/cart_page.dart';

class AppRouter {
  Route? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case Routes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingPage());
      case Routes.login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case Routes.signup:
        return MaterialPageRoute(builder: (_) => const SignupPage());
      case Routes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordPage());
      case Routes.otpVerification:
        return MaterialPageRoute(builder: (_) => const OtpVerificationPage());
      case Routes.home:
        return MaterialPageRoute(builder: (_) => const MainPage());
      case Routes.driverDetails:
        final driver = settings.arguments as DriverEntity;
        return MaterialPageRoute(
          builder: (_) => DriverDetailsPage(driver: driver),
        );
      case Routes.cart:
        return MaterialPageRoute(
          builder: (_) => const CartPage(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
