// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:suqya/core/theme/app_colors.dart';
import 'package:suqya/core/theme/cubit/theme_cubit.dart';
import 'package:suqya/core/theme/cubit/theme_state.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_state.dart';
import 'package:suqya/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:suqya/features/profile/presentation/cubit/profile_state.dart';
import 'package:suqya/core/language/cubit/language_cubit.dart';
import 'package:suqya/core/routing/routes.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoading = false;

  void _showImagePickerOptions() {
    final profileCubit = context.read<ProfileCubit>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: Colors.blue),
              title: Text('gallery'.tr()),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                profileCubit.pickAndUploadImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: Colors.blue),
              title: Text('camera'.tr()),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                profileCubit.pickAndUploadImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileBottomSheet(String currentName, String? currentPhone) {
    final nameController = TextEditingController(text: currentName);
    final phoneController = TextEditingController(text: currentPhone ?? '');
    final formKey = GlobalKey<FormState>();
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (contextBottomSheet) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(contextBottomSheet).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.withAlpha(76),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                Text('edit_profile'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    hintText: 'name'.tr(),
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    filled: theme.inputDecorationTheme.filled,
                    fillColor: theme.inputDecorationTheme.fillColor,
                    border: theme.inputDecorationTheme.border,
                    enabledBorder: theme.inputDecorationTheme.enabledBorder,
                    focusedBorder: theme.inputDecorationTheme.focusedBorder,
                  ),
                  validator: (value) => value!.isEmpty ? 'name_required'.tr() : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText: 'phone'.tr(),
                    prefixIcon: const Icon(Icons.phone_outlined),
                    filled: theme.inputDecorationTheme.filled,
                    fillColor: theme.inputDecorationTheme.fillColor,
                    border: theme.inputDecorationTheme.border,
                    enabledBorder: theme.inputDecorationTheme.enabledBorder,
                    focusedBorder: theme.inputDecorationTheme.focusedBorder,
                  ),
                  validator: (value) => value!.isEmpty ? 'phone_required'.tr() : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(contextBottomSheet);
                        context.read<ProfileCubit>().updateProfileData(
                              nameController.text.trim(),
                              phoneController.text.trim(),
                            );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Text('save'.tr(), style: const TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLanguageDialog() {
    final currentLang = context.read<LanguageCubit>().state.languageCode;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('language'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('العربية'),
                trailing: currentLang == 'ar' ? const Icon(Icons.check_circle_rounded, color: Colors.blue) : null,
                onTap: () {
                  Navigator.pop(context);
                  _changeLanguageWithLoading('ar');
                },
              ),
              ListTile(
                title: const Text('English'),
                trailing: currentLang == 'en' ? const Icon(Icons.check_circle_rounded, color: Colors.blue) : null,
                onTap: () {
                  Navigator.pop(context);
                  _changeLanguageWithLoading('en');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _changeLanguageWithLoading(String langCode) async {
    if (context.read<LanguageCubit>().state.languageCode == langCode) return;
    
    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      context.read<LanguageCubit>().changeLanguage(langCode);
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (contextDialog) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('logout_confirmation'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialog),
              child: Text('cancel'.tr(), style: const TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(contextDialog);
                context.read<AuthCubit>().logout();
                Navigator.pushNamedAndRemoveUntil(context, Routes.login, (route) => false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('confirm'.tr()),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.cardDark : Colors.white;

    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoading) {
          setState(() { _isLoading = true; });
        } else if (state is ProfileSuccess) {
          setState(() { _isLoading = false; });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message.tr()), backgroundColor: Colors.green),
          );
        } else if (state is ProfileError) {
          setState(() { _isLoading = false; });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message.tr()), backgroundColor: Colors.red),
          );
        }
      },
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: Text(
                'profile'.tr(),
                style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppColors.textDark : Colors.black87),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
            ),
            body: SafeArea(
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, authState) {
                  if (authState is AuthAuthenticated) {
                    final user = authState.user;
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          children: [
                            const SizedBox(height: 20),
                            // Header Section
                            _buildHeader(isDark, theme, user.name, user.email, user.profilePictureUrl),
                            const SizedBox(height: 30),

                            // Account Section
                            _buildSectionHeader('account_section'.tr(), isDark),
                            const SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(20),
                                border: isDark ? Border.all(color: AppColors.borderDark.withAlpha(128)) : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: isDark ? Colors.black.withAlpha(64) : Colors.grey.withAlpha(26),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  _buildSettingsTile(
                                    icon: Icons.edit_rounded,
                                    title: 'edit_profile'.tr(),
                                    onTap: () => _showEditProfileBottomSheet(user.name, user.phoneNumber),
                                    isDark: isDark,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Preferences Section
                            _buildSectionHeader('preferences_section'.tr(), isDark),
                            const SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(20),
                                border: isDark ? Border.all(color: AppColors.borderDark.withAlpha(128)) : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: isDark ? Colors.black.withAlpha(64) : Colors.grey.withAlpha(26),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  BlocBuilder<ThemeCubit, ThemeState>(
                                    builder: (context, state) {
                                      return _buildSettingsTile(
                                        icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                        title: 'theme'.tr(),
                                        subtitle: isDark ? 'dark_mode'.tr() : 'light_mode'.tr(),
                                        trailing: Switch(
                                          value: isDark,
                                          activeColor: Colors.blue,
                                          onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                                        ),
                                        isDark: isDark,
                                        onTap: () => context.read<ThemeCubit>().toggleTheme(),
                                      );
                                    },
                                  ),
                                  const Divider(height: 1, indent: 60, endIndent: 20),
                                  _buildSettingsTile(
                                    icon: Icons.language_rounded,
                                    title: 'language'.tr(),
                                    subtitle: context.locale.languageCode == 'ar' ? 'العربية' : 'English',
                                    onTap: _showLanguageDialog,
                                    isDark: isDark,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Logout Section
                            Container(
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(20),
                                border: isDark ? Border.all(color: AppColors.borderDark.withAlpha(128)) : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: isDark ? Colors.black.withAlpha(64) : Colors.grey.withAlpha(26),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: _buildSettingsTile(
                                icon: Icons.logout_rounded,
                                title: 'logout'.tr(),
                                textColor: Colors.redAccent,
                                iconColor: Colors.redAccent,
                                onTap: _showLogoutConfirmation,
                                isDark: isDark,
                                hideTrailing: true,
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    );
                  }
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withAlpha(128),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.blue),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Align(
      alignment: context.locale.languageCode == 'ar' ? Alignment.centerRight : Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDark ? AppColors.textSecondaryDark : Colors.grey.shade600,
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, ThemeData theme, String userName, String userEmail, String? profilePictureUrl) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.blue.withAlpha(26),
                  shape: BoxShape.circle,
                  image: profilePictureUrl != null && profilePictureUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(profilePictureUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                  border: Border.all(color: Colors.blue.withAlpha(128), width: 3),
                ),
                child: profilePictureUrl == null || profilePictureUrl.isEmpty
                    ? Center(
                        child: Text(
                          userName.isNotEmpty ? userName.substring(0, 1).toUpperCase() : '؟',
                          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _showImagePickerOptions,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.scaffoldBackgroundColor, width: 3),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            userName,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textDark : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            userEmail,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? AppColors.textSecondaryDark : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
    required bool isDark,
    bool hideTrailing = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (iconColor ?? Colors.blue).withAlpha(26),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor ?? Colors.blue, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: textColor ?? (isDark ? AppColors.textDark : Colors.black87),
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.textSecondaryDark : Colors.black54,
              ),
            )
          : null,
      trailing: hideTrailing
          ? null
          : (trailing ??
              Icon(
                context.locale.languageCode == 'ar'
                    ? Icons.arrow_back_ios_new_rounded
                    : Icons.arrow_forward_ios_rounded,
                size: 16,
                color: isDark ? AppColors.textSecondaryDark : Colors.grey,
              )),
      onTap: onTap,
    );
  }
}

