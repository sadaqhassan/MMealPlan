import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mmealplan/core/services/supabase_service.dart';
import 'package:mmealplan/data/models/profile_model.dart';

class AuthRepository {
  final SupabaseClient _supabase = Get.find<SupabaseService>().client;

  // Get current user session
  User? get currentUser => _supabase.auth.currentUser;

  // Session stream for auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Sign In with email & password
  Future<AuthResponse> signIn({required String email, required String password}) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } on AuthException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'An unexpected error occurred during sign in. Please try again.';
    }
  }

  // Sign Up with email, password & name
  Future<AuthResponse> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );
      return response;
    } on AuthException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'An unexpected error occurred during registration. Please try again.';
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } on AuthException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'An error occurred while signing out.';
    }
  }

  // Fetch Profile details
  Future<ProfileModel> fetchProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) {
        throw 'Profile not found.';
      }
      return ProfileModel.fromJson(response);
    } catch (e) {
      print('Fetch profile error: $e');
      throw 'Failed to load user profile. Please pull to refresh or re-login.';
    }
  }

  // Update Profile name
  Future<void> updateProfile({required String userId, required String name}) async {
    try {
      await _supabase.from('profiles').update({
        'name': name,
      }).eq('id', userId);
    } catch (e) {
      print('Update profile error: $e');
      throw 'Failed to update profile name. Please try again.';
    }
  }
}
