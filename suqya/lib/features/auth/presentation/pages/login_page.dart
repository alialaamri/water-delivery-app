// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:suqya/core/routing/routes.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false);
            } else if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message.tr()),
                  backgroundColor: theme.colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            }
          },
          builder: (context, state) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 32.0, vertical: 24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsetsDirectional.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.cardColor,
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withAlpha(40), // ~0.15 opacity
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Icon(Icons.water_drop_rounded, size: 80, color: colorScheme.primary),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'welcome_back'.tr(),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'login_subtitle'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurface,
                        ),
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
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'password_hint'.tr(),
                          prefixIcon: Icon(Icons.lock_outline_rounded, color: colorScheme.primary),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                              color: theme.iconTheme.color?.withAlpha(150),
                            ),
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
                      const SizedBox(height: 12),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: () => Navigator.pushNamed(context, Routes.forgotPassword),
                          child: Text(
                            'forgot_password'.tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (state is AuthLoading)
                        const Center(child: CircularProgressIndicator())
                      else
                        SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                context.read<AuthCubit>().login(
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
                            child: Text(
                              'login_button'.tr(),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      
                      const SizedBox(height: 32),
                      
                      // Divider OR
                      Row(
                        children: [
                          Expanded(child: Divider(color: theme.dividerColor)),
                          Padding(
                            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                            child: Text(
                              'or'.tr(),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textTheme.bodySmall?.color,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: theme.dividerColor)),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Google, Facebook, Biometrics
                      if (state is AuthLoading)
                        const SizedBox.shrink()
                      else
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildCircularSocialButton(
                              context,
                              icon: const CustomPaint(
                                size: Size(28, 28),
                                painter: GoogleLogoPainter(),
                              ),
                              onTap: () {
                                context.read<AuthCubit>().loginWithGoogle();
                              },
                              theme: theme,
                            ),
                            const SizedBox(width: 32),
                            _buildCircularSocialButton(
                              context,
                              icon: const Icon(Icons.facebook, color: Color(0xFF1877F2), size: 34),
                              onTap: () {
                                context.read<AuthCubit>().loginWithFacebook();
                              },
                              theme: theme,
                            ),
                            const SizedBox(width: 32),
                            _buildCircularSocialButton(
                              context,
                              icon: Icon(
                                Icons.fingerprint_rounded,
                                size: 34,
                                color: colorScheme.primary,
                              ),
                              onTap: () {
                                context.read<AuthCubit>().loginWithBiometrics();
                              },
                              theme: theme,
                            ),
                          ],
                        ),

                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'no_account'.tr(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pushNamed(context, Routes.signup),
                            child: Text(
                              'create_account'.tr(),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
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

  Widget _buildCircularSocialButton(BuildContext context, {required Widget icon, required VoidCallback onTap, required ThemeData theme}) {
    return Material(
      color: theme.cardColor,
      shape: CircleBorder(side: BorderSide(color: theme.dividerColor, width: 1)),
      elevation: 2,
      shadowColor: theme.shadowColor.withAlpha(20),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          child: icon,
        ),
      ),
    );
  }
}

/// A custom painter to draw the authentic Google "G" logo precisely.
class GoogleLogoPainter extends CustomPainter {
  const GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Google Brand Colors
    const Color blue = Color(0xFF4285F4);
    const Color red = Color(0xFFEA4335);
    const Color yellow = Color(0xFFFBBC05);
    const Color green = Color(0xFF34A853);

    // Thickness of the "G" lines
    final double strokeWidth = w * 0.22;
    final double radius = (w - strokeWidth) / 2;
    final Offset center = Offset(w / 2, h / 2);

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Red part (Top)
    paint.color = red;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159, // Start at 180 deg
      1.5708,   // Sweep 90 deg
      false,
      paint,
    );

    // Yellow part (Left)
    paint.color = yellow;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159, // Start at 180 deg
      -1.5708,  // Sweep -90 deg
      false,
      paint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -4.71239, // Start at 270 deg (bottom)
      0.7854,   // Sweep 45 deg
      false,
      paint,
    );

    // Green part (Bottom)
    paint.color = green;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      1.5708,   // Start at 90 deg
      0.7854,   // Sweep 45 deg
      false,
      paint,
    );
    
    // Additional fix for smooth joints
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0.7854,   // Start at 45 deg
      0.7854,   // Sweep 45 deg
      false,
      paint,
    );

    // Blue part (Right & Center bar)
    paint.color = blue;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,        // Start at 0 deg (right)
      0.7854,   // Sweep 45 deg
      false,
      paint,
    );
    // Draw the horizontal bar
    paint.style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTRB(
        center.dx,
        center.dy - strokeWidth / 2,
        w - strokeWidth * 0.1,
        center.dy + strokeWidth / 2,
      ),
      paint,
    );
    
    // Draw a small curve to connect top right blue to red (imperfect, but acceptable for generic icon)
    paint.style = PaintingStyle.stroke;
    paint.color = red;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      1.2,
      false,
      paint,
    );
    
    paint.color = blue;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -0.3,
      0.4,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
