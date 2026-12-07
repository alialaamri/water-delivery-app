import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/core/routing/routes.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Start a 2-second timer to ensure Splash shows for at least 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        final state = context.read<AuthCubit>().state;
        if (state is! AuthLoading && state is! AuthInitial) {
          _navigateBasedOnState(state);
        }
      }
    });
  }

  void _navigateBasedOnState(AuthState state) {
    if (state is AuthAuthenticated) {
      Navigator.pushReplacementNamed(context, Routes.home);
    } else if (state is AuthUnauthenticated || state is AuthError) {
      Navigator.pushReplacementNamed(context, Routes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // If state changes AFTER the initial 2 seconds, route accordingly
        if (state is! AuthLoading && state is! AuthInitial) {
           _navigateBasedOnState(state);
        }
      },
      child: const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}
