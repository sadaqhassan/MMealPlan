import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mmealplan/core/constants/app_constants.dart';
import 'package:mmealplan/core/routes/app_routes.dart';
import 'package:mmealplan/core/theme/app_theme.dart';
import 'package:mmealplan/data/models/profile_model.dart';
import 'package:mmealplan/data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();

  // Expose current user session
  User? get currentUser => _authRepository.currentUser;

  // Loading state
  final RxBool isLoading = false.obs;

  // Cached User Profile
  final Rxn<ProfileModel> userProfile = Rxn<ProfileModel>();

  // Text Controllers for Authentication Forms
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  final registerNameController = TextEditingController();
  final registerEmailController = TextEditingController();
  final registerPasswordController = TextEditingController();
  final registerConfirmPasswordController = TextEditingController();

  // Password Visibility toggles
  final RxBool showLoginPassword = false.obs;
  final RxBool showRegisterPassword = false.obs;
  final RxBool showRegisterConfirmPassword = false.obs;

  // Stream subscription for session monitoring
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void onInit() {
    super.onInit();
    // Listen to Supabase auth changes
    _authSubscription = _authRepository.authStateChanges.listen((state) {
      _handleAuthStateChange(state);
    });
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    loginEmailController.dispose();
    loginPasswordController.dispose();
    registerNameController.dispose();
    registerEmailController.dispose();
    registerPasswordController.dispose();
    registerConfirmPasswordController.dispose();
    super.onClose();
  }

  // Handle auto-login / navigation triggers from session state changes
  void _handleAuthStateChange(AuthState state) async {
    final event = state.event;
    final session = state.session;

    if (event == AuthChangeEvent.signedIn && session != null) {
      await fetchUserProfile(session.user.id);
      Get.offAllNamed(AppRoutes.dashboard);
    } else if (event == AuthChangeEvent.signedOut) {
      userProfile.value = null;
      Get.offAllNamed(AppRoutes.login);
    }
  }

  // Check authentication on app startup (called by Splash)
  Future<void> checkInitialAuth() async {
    // Artificial small delay to make the splash look beautiful
    await Future.delayed(const Duration(seconds: 2));

    final prefs = await SharedPreferences.getInstance();
    final isFirstRun = prefs.getBool(AppConstants.keyIsFirstRun) ?? true;

    if (isFirstRun) {
      Get.offAllNamed(AppRoutes.onboarding);
      return;
    }

    final user = _authRepository.currentUser;
    if (user != null) {
      try {
        await fetchUserProfile(user.id);
        Get.offAllNamed(AppRoutes.dashboard);
      } catch (e) {
        // If profile fetch fails, route to login
        Get.offAllNamed(AppRoutes.login);
      }
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  // Complete onboarding
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsFirstRun, false);
    Get.offAllNamed(AppRoutes.login);
  }

  // Retrieve user profiles
  Future<void> fetchUserProfile(String userId) async {
    try {
      final profile = await _authRepository.fetchProfile(userId);
      userProfile.value = profile;
    } catch (e) {
      print('Fetch profile error in controller: $e');
      rethrow;
    }
  }

  // Sign In action
  Future<void> signIn() async {
    final email = loginEmailController.text.trim();
    final password = loginPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackbar('Error', 'Please fill in all credentials.', isError: true);
      return;
    }

    isLoading.value = true;
    try {
      await _authRepository.signIn(email: email, password: password);
      // Clean up textfields on success
      loginEmailController.clear();
      loginPasswordController.clear();
    } catch (e) {
      _showSnackbar('Sign In Failed', e.toString(), isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  // Register action
  Future<void> register() async {
    final name = registerNameController.text.trim();
    final email = registerEmailController.text.trim();
    final password = registerPasswordController.text.trim();
    final confirmPassword = registerConfirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showSnackbar('Error', 'Please fill in all registration fields.', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showSnackbar('Error', 'Passwords do not match.', isError: true);
      return;
    }

    if (password.length < 6) {
      _showSnackbar('Error', 'Password must be at least 6 characters.', isError: true);
      return;
    }

    isLoading.value = true;
    try {
      await _authRepository.signUp(name: name, email: email, password: password);
      
      // Clean inputs
      registerNameController.clear();
      registerEmailController.clear();
      registerPasswordController.clear();
      registerConfirmPasswordController.clear();
      
      _showSnackbar('Success', 'Account registered successfully! Welcome.', isError: false);
    } catch (e) {
      _showSnackbar('Registration Failed', e.toString(), isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  // Sign Out action
  Future<void> signOut() async {
    isLoading.value = true;
    try {
      await _authRepository.signOut();
    } catch (e) {
      _showSnackbar('Sign Out Error', e.toString(), isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  // Update profile name
  Future<void> updateProfileName(String newName) async {
    final user = _authRepository.currentUser;
    if (user == null) return;

    isLoading.value = true;
    try {
      await _authRepository.updateProfile(userId: user.id, name: newName);
      if (userProfile.value != null) {
        userProfile.value = userProfile.value!.copyWith(name: newName);
      }
      _showSnackbar('Success', 'Profile name updated successfully.');
    } catch (e) {
      _showSnackbar('Error', e.toString(), isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  // Utility snackbar display helper
  void _showSnackbar(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? Colors.red.shade800 : AppTheme.primaryColor,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
  }
}
