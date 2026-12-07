// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:suqya/core/theme/app_colors.dart';
import 'package:suqya/features/home/domain/entities/driver_entity.dart';
import 'package:suqya/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:suqya/features/home/presentation/cubit/home_cubit.dart';

class DriverDetailsPage extends StatefulWidget {
  final DriverEntity driver;

  const DriverDetailsPage({super.key, required this.driver});

  @override
  State<DriverDetailsPage> createState() => _DriverDetailsPageState();
}

class _DriverDetailsPageState extends State<DriverDetailsPage> {
  int _userRating = 0;

  @override
  void initState() {
    super.initState();
    _userRating = widget.driver.rating.round();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'driver_details'.tr(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textDark : Colors.black87,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? AppColors.textDark : Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileSection(isDark),
            const SizedBox(height: 24),
            Text(
              'information'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textDark : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoList(context, isDark),
            const SizedBox(height: 32),
            _buildActionButtons(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: isDark ? Border.all(color: AppColors.borderDark.withOpacity(0.5)) : null,
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.2) : Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2196F3), Color(0xFF03A9F4)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5)),
              ],
            ),
            child: const Icon(Icons.person_rounded, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            widget.driver.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textDark : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildRatingStars(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.driver.isAvailable
                      ? (isDark ? Colors.green.withOpacity(0.2) : Colors.green.withOpacity(0.1))
                      : (isDark ? Colors.red.withOpacity(0.2) : Colors.red.withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.driver.isAvailable ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: widget.driver.isAvailable ? Colors.greenAccent : Colors.redAccent,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.driver.isAvailable ? 'filter_available'.tr() : 'filter_busy'.tr(),
                      style: TextStyle(
                        color: widget.driver.isAvailable ? (isDark ? Colors.greenAccent : Colors.green) : Colors.redAccent,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatingStars() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () {
            setState(() {
              _userRating = index + 1;
              context.read<HomeCubit>().updateDriverRating(widget.driver.id, _userRating.toDouble());
            });
          },
          child: Icon(
            index < _userRating ? Icons.star_rounded : Icons.star_outline_rounded,
            color: Colors.amber,
            size: 26,
          ),
        );
      }),
    );
  }

  Widget _buildInfoList(BuildContext context, bool isDark) {
    return Column(
      children: [
        _buildListTile(
          title: 'phone_number'.tr(),
          subtitle: widget.driver.phone,
          icon: Icons.phone_rounded,
          color: Colors.blue,
          isDark: isDark,
          onTap: () {
            Clipboard.setData(ClipboardData(text: widget.driver.phone));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('phone_copied'.tr()),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                duration: const Duration(seconds: 2),
              ),
            );
          },
          trailingIcon: Icons.copy_rounded,
        ),
        const SizedBox(height: 12),
        _buildListTile(
          title: 'truck_capacity'.tr(),
          subtitle: widget.driver.truckSize.tr(),
          icon: Icons.water_drop_rounded,
          color: Colors.cyan,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildListTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDark,
    VoidCallback? onTap,
    IconData? trailingIcon,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isDark ? Border.all(color: AppColors.borderDark.withOpacity(0.5)) : Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.textSecondaryDark : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textDark : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingIcon != null)
                Icon(
                  trailingIcon,
                  color: isDark ? AppColors.textSecondaryDark : Colors.grey.shade400,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isDark) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'estimated_price'.tr(),
              style: TextStyle(
                fontSize: 16,
                color: isDark ? AppColors.textSecondaryDark : Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${widget.driver.price.toInt()} ${'currency_sar'.tr()}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2196F3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: widget.driver.isAvailable
                ? () {
                    context.read<CartCubit>().addDriverToCart(widget.driver);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('تمت إضافة السائق إلى السلة بنجاح!'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                    Navigator.pop(context);
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              disabledBackgroundColor: isDark ? AppColors.borderDark : Colors.grey.shade300,
              disabledForegroundColor: isDark ? AppColors.textSecondaryDark : Colors.grey.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: widget.driver.isAvailable ? 4 : 0,
              shadowColor: Colors.blue.withOpacity(0.4),
            ),
            child: Text(
              widget.driver.isAvailable ? 'confirm_booking'.tr() : 'driver_is_busy'.tr(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}
