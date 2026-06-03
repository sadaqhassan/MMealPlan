import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mmealplan/core/theme/app_theme.dart';
import 'package:mmealplan/modules/auth/controllers/auth_controller.dart';
import 'package:mmealplan/modules/profile/controllers/profile_controller.dart';
import 'package:mmealplan/widgets/custom_button.dart';
import 'package:mmealplan/widgets/custom_textfield.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final profileController = Get.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 16),
              
              // Profile Avatar Banner
              Obx(() {
                final name = authController.userProfile.value?.name ?? 'User';
                final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
                return Hero(
                  tag: 'profile-avatar',
                  child: Container(
                    height: 96,
                    width: 96,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withValues(alpha: 0.15),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 36,
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              
              // Name and Email Labels
              Obx(() {
                final name = authController.userProfile.value?.name ?? 'User';
                final email = authController.userProfile.value?.email ?? '';
                return Column(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 36),
              
              // Information details card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.secondaryColor, width: 1.2),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppTheme.primaryColor, size: 24),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Account Type',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Premium Planner',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Obx(() {
                      final joined = authController.userProfile.value?.createdAt ?? DateTime.now();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Joined',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('MMM yyyy').format(joined),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Settings list options card
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded, color: AppTheme.primaryColor),
                        title: const Text('Update Profile Name', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Change display name'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textSecondaryColor),
                        onTap: () => _showEditNameDialog(context, profileController),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Divider(color: Color(0xFFF0F4F4), height: 1),
                      ),
                      ListTile(
                        leading: const Icon(Icons.lock_outline_rounded, color: AppTheme.primaryColor),
                        title: const Text('Reset Password', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Sent to registered email'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textSecondaryColor),
                        onTap: () {
                          Get.snackbar(
                            'Reset Sent',
                            'Password reset links have been dispatched to your email.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppTheme.primaryColor,
                            colorText: Colors.white,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // App Settings Details card
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: true,
                        onChanged: (val) {},
                        title: const Text('Daily Reminders', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Alert me to log tomorrow\'s recipes'),
                        secondary: const Icon(Icons.notifications_active_outlined, color: AppTheme.primaryColor),
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppTheme.primaryColor,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 48),
              
              // Logout Action Trigger
              Obx(() => CustomButton(
                    text: 'Sign Out',
                    isOutline: true,
                    isLoading: authController.isLoading.value,
                    icon: Icons.logout_rounded,
                    onPressed: profileController.logout,
                  )),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Popup Dialog to Update Profile Name
  void _showEditNameDialog(BuildContext context, ProfileController controller) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Update Name',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: controller.nameController,
              labelText: 'Display Name',
              hintText: 'Enter new name',
              prefixIcon: Icons.person_outline_rounded,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          Obx(() {
            final authController = Get.find<AuthController>();
            return ElevatedButton(
              onPressed: authController.isLoading.value
                  ? null
                  : () async {
                      await controller.updateProfileName();
                      Get.back();
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(100, 44),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: authController.isLoading.value
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                    )
                  : const Text('Save'),
            );
          }),
        ],
      ),
    );
  }
}
