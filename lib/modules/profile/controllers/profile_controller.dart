import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mmealplan/modules/auth/controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Text controller for editing name dialog
  final nameController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Pre-populate with current name
    nameController.text = _authController.userProfile.value?.name ?? '';
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }

  // Update profile name
  Future<void> updateProfileName() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Profile name cannot be empty.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
      );
      return;
    }

    await _authController.updateProfileName(name);
  }

  // Logout action
  Future<void> logout() async {
    Get.dialog(
      AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to sign out of MMealPlan?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Dismiss dialog
              _authController.signOut();
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
