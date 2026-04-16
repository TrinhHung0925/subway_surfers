import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../resource/app_colors.dart';
import 'setting_controller.dart';

class SettingView extends StatefulWidget {
  SettingView({super.key}) {
    if (!Get.isRegistered<SettingController>()) {
      Get.put(SettingController());
    }
  }

  @override
  State<SettingView> createState() => _SettingViewState();
}

class _SettingViewState extends State<SettingView> {
  var controller = Get.find<SettingController>();

  @override
  void dispose() {
    Get.delete<SettingController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgDark, AppColors.bgMedium],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: controller.onBack,
                      child: Container(
                        width: 44.w,
                        height: 44.w,
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 20.w),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Text(
                      'SETTINGS',
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30.h),

              // Sound toggle
              _buildToggleItem(
                icon: Icons.volume_up_rounded,
                label: 'Sound',
                value: controller.soundEnabled,
                onTap: controller.toggleSound,
              ),
              SizedBox(height: 16.h),

              // Vibration toggle
              _buildToggleItem(
                icon: Icons.vibration,
                label: 'Vibration',
                value: controller.vibrationEnabled,
                onTap: controller.toggleVibration,
              ),
              SizedBox(height: 40.h),

              // Reset high score
              GestureDetector(
                onTap: () {
                  Get.dialog(
                    AlertDialog(
                      backgroundColor: AppColors.bgMedium,
                      title: const Text('Reset High Score', style: TextStyle(color: AppColors.white)),
                      content: const Text(
                        'Are you sure you want to reset your high score?',
                        style: TextStyle(color: AppColors.textGray),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Get.back(),
                          child: const Text('Cancel', style: TextStyle(color: AppColors.textGray)),
                        ),
                        TextButton(
                          onPressed: () {
                            controller.resetHighScore();
                            Get.back();
                            Get.snackbar(
                              'Done',
                              'High score has been reset',
                              backgroundColor: AppColors.green.withValues(alpha: 0.8),
                              colorText: AppColors.white,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          },
                          child: const Text('Reset', style: TextStyle(color: AppColors.red)),
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 24.w),
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    color: AppColors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.restart_alt, color: AppColors.red, size: 26.w),
                      SizedBox(width: 14.w),
                      Text(
                        'Reset High Score',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: AppColors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleItem({
    required IconData icon,
    required String label,
    required RxBool value,
    required VoidCallback onTap,
  }) {
    return Obx(() => GestureDetector(
          onTap: onTap,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 24.w),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.white, size: 26.w),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  width: 52.w,
                  height: 30.h,
                  decoration: BoxDecoration(
                    color: value.value ? AppColors.green : AppColors.textGray,
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: AnimatedAlign(
                    alignment: value.value ? Alignment.centerRight : Alignment.centerLeft,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 26.w,
                      height: 26.w,
                      margin: EdgeInsets.symmetric(horizontal: 2.w),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
