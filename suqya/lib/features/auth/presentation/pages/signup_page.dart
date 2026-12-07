// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:suqya/core/routing/routes.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_state.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false);
            } else if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message.tr()),
                  backgroundColor: colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            }
          },
          builder: (context, state) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 32.0, vertical: 12.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'signup_title'.tr(),
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'signup_subtitle'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      TextFormField(
                        controller: _nameController,
                        style: TextStyle(color: colorScheme.onSurface),
                        decoration: InputDecoration(
                          hintText: 'full_name_hint'.tr(),
                          prefixIcon: Icon(Icons.person_outline_rounded, color: colorScheme.primary),
                          filled: theme.inputDecorationTheme.filled,
                          fillColor: theme.inputDecorationTheme.fillColor,
                          border: theme.inputDecorationTheme.border,
                          enabledBorder: theme.inputDecorationTheme.enabledBorder,
                          focusedBorder: theme.inputDecorationTheme.focusedBorder,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'full_name_required'.tr();
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: colorScheme.onSurface),
                        decoration: InputDecoration(
                          hintText: 'email_hint'.tr(),
                          prefixIcon: Icon(Icons.email_outlined, color: colorScheme.primary),
                          filled: theme.inputDecorationTheme.filled,
                          fillColor: theme.inputDecorationTheme.fillColor,
                          border: theme.inputDecorationTheme.border,
                          enabledBorder: theme.inputDecorationTheme.enabledBorder,
                          focusedBorder: theme.inputDecorationTheme.focusedBorder,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'email_required'.tr();
                          if (!value.contains('@')) return 'email_invalid'.tr();
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        style: TextStyle(color: colorScheme.onSurface),
                        decoration: InputDecoration(
                          hintText: 'password_hint'.tr(),
                          prefixIcon: Icon(Icons.lock_outline_rounded, color: colorScheme.primary),
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: colorScheme.onSurfaceVariant),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          filled: theme.inputDecorationTheme.filled,
                          fillColor: theme.inputDecorationTheme.fillColor,
                          border: theme.inputDecorationTheme.border,
                          enabledBorder: theme.inputDecorationTheme.enabledBorder,
                          focusedBorder: theme.inputDecorationTheme.focusedBorder,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'password_required'.tr();
                          if (value.length < 6) return 'password_too_short'.tr();
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        style: TextStyle(color: colorScheme.onSurface),
                        decoration: InputDecoration(
                          hintText: 'confirm_password_hint'.tr(),
                          prefixIcon: Icon(Icons.lock_outline_rounded, color: colorScheme.primary),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility, color: colorScheme.onSurfaceVariant),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                            },
                          ),
                          filled: theme.inputDecorationTheme.filled,
                          fillColor: theme.inputDecorationTheme.fillColor,
                          border: theme.inputDecorationTheme.border,
                          enabledBorder: theme.inputDecorationTheme.enabledBorder,
                          focusedBorder: theme.inputDecorationTheme.focusedBorder,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'password_required'.tr();
                          if (value != _passwordController.text) return 'password_mismatch'.tr();
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),
                      if (state is AuthLoading)
                        const Center(child: CircularProgressIndicator())
                      else
                        SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                context.read<AuthCubit>().signUp(
                                      name: _nameController.text,
                                      email: _emailController.text,
                                      password: _passwordController.text,
                                    );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 5,
                              shadowColor: colorScheme.primary.withAlpha(100),
                            ),
                            child: Text('signup_button'.tr(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('already_have_account'.tr(), style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('login_now'.tr(), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colorScheme.primary)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
