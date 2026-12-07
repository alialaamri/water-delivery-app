import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/features/auth/domain/usecases/login_usecase.dart';
import 'package:suqya/features/auth/domain/usecases/signup_usecase.dart';
import 'package:suqya/features/auth/domain/usecases/biometric_login_usecase.dart';
import 'package:suqya/features/auth/domain/usecases/google_login_usecase.dart';
import 'package:suqya/features/auth/domain/usecases/facebook_login_usecase.dart';
import 'package:suqya/features/auth/domain/repositories/auth_repository.dart';
import 'package:suqya/features/auth/domain/entities/user_entity.dart' as suqya_user;
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;
  final SignUpUseCase signUpUseCase;
  final BiometricLoginUseCase biometricLoginUseCase;
  final GoogleLoginUseCase googleLoginUseCase;
  final FacebookLoginUseCase facebookLoginUseCase;
  final AuthRepository authRepository;

  AuthCubit({
    required this.loginUseCase,
    required this.signUpUseCase,
    required this.biometricLoginUseCase,
    required this.googleLoginUseCase,
    required this.facebookLoginUseCase,
    required this.authRepository,
  }) : super(AuthInitial());

  Future<void> checkCurrentUser() async {
    // For testing auth flow, force unauthenticated
    emit(AuthUnauthenticated());
  }

  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());
    final result = await loginUseCase(LoginParams(email: email, password: password));
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> signUp({required String name, required String email, required String password}) async {
    emit(AuthLoading());
    final result = await signUpUseCase(SignUpParams(name: name, email: email, password: password));
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    emit(AuthLoading());
    debugPrint('AuthCubit: Requesting password reset for email: $email');
    final result = await authRepository.sendPasswordResetEmail(email: email);
    result.fold(
      (failure) {
        debugPrint('AuthCubit: Password reset failed with error: ${failure.message}');
        emit(AuthError(failure.message));
      },
      (_) {
        debugPrint('AuthCubit: Password reset successful.');
        emit(AuthMessage('reset_link_sent'));
        emit(AuthInitial());
      },
    );
  }

  void updateUser(suqya_user.UserEntity updatedUser) {
    emit(AuthAuthenticated(updatedUser));
  }

  Future<void> loginWithBiometrics() async {
    emit(AuthLoading());
    final result = await biometricLoginUseCase();
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> loginWithGoogle() async {
    emit(AuthLoading());
    final result = await googleLoginUseCase();
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> loginWithFacebook() async {
    emit(AuthLoading());
    final result = await facebookLoginUseCase();
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> logout() async {
    emit(AuthLoading());
    final result = await authRepository.logout();
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(AuthUnauthenticated()),
    );
  }
}
