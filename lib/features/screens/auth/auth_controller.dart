import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/storage_service.dart';
import '../../navigation/bottom_nav.dart';
import 'signup_screen.dart';

/// Manages Supabase phone OTP authentication, session restoration, and user cache.
class AuthController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  final isLoading = false.obs;

  /// Cached user data kept in memory for instant UI loads.
  final RxMap<String, dynamic> cachedUser = <String, dynamic>{}.obs;

  String _formatPhone(String phone) {
    String cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '88$cleanPhone';
    }
    return '+$cleanPhone';
  }

  /// Restores a previously saved Supabase session at app startup.
  Future<bool> tryRestoreSession() async {
    try {
      final accessToken = await StorageService.getAccessToken();
      final refreshToken = await StorageService.getRefreshToken();

      if (accessToken == null || refreshToken == null) return false;

      await _supabase.auth.setSession(refreshToken);

      final cached = await StorageService.getUserData();
      if (cached != null) {
        cachedUser.assignAll(cached);
      }

      if (_supabase.auth.currentUser != null) {
        _refreshUserData(_supabase.auth.currentUser!.id);
      }

      return _supabase.auth.currentSession != null;
    } catch (e) {
      debugPrint('[AUTH] restore failed: $e');
      await StorageService.clear();
      return false;
    }
  }

  Future<void> _refreshUserData(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (response != null) {
        cachedUser.assignAll(response);
        await StorageService.saveUserData(response);
      }
    } catch (e) {
      debugPrint('Failed to refresh user data: $e');
    }
  }

  /// Forces a background/manual refresh of the current user's profile.
  Future<void> refreshProfile() async {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      await _refreshUserData(user.id);
    }
  }

  /// Sends a 6-digit SMS OTP via Supabase Auth.
  Future<bool> sendOtp(String phone, String name) async {
    if (phone.isEmpty) return false;
    final formattedPhone = _formatPhone(phone);

    try {
      isLoading.value = true;
      await _supabase.auth.signInWithOtp(
        phone: formattedPhone,
        data: {'name': name},
      );
      Get.snackbar(
        'Success',
        'OTP Sent to Your Mobile Number',
        backgroundColor: const Color(0xFF22C55E),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
      return true;
    } on AuthException catch (e) {
      Get.snackbar(
        'Error',
        e.message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Verifies the SMS OTP, persists session tokens, and routes to [BottomNav].
  Future<void> verifyOtp(String phone, String otp, {String? name}) async {
    if (otp.length < 6) {
      Get.snackbar(
        'Error',
        'Please enter the complete 6-digit OTP',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final formattedPhone = _formatPhone(phone);

    try {
      isLoading.value = true;

      final response = await _supabase.auth.verifyOTP(
        type: OtpType.sms,
        token: otp,
        phone: formattedPhone,
      );

      if (response.session != null) {
        await StorageService.saveSession(
          accessToken: response.session!.accessToken,
          refreshToken: response.session!.refreshToken!,
        );

        if (name != null && name.isNotEmpty) {
          try {
            await _supabase.from('users').upsert({
              'id': response.user!.id,
              'phone': formattedPhone,
              'name': name,
            });
          } catch (e) {
            debugPrint('Failed to save name to DB: $e');
          }
        }

        await _refreshUserData(response.user!.id);

        Get.snackbar(
          'Success',
          'Login successful!',
          backgroundColor: const Color(0xFF22C55E),
          colorText: Colors.white,
        );

        Get.offAll(() => const BottomNav());
      } else {
        Get.snackbar(
          'Error',
          'Session not created. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } on AuthException catch (e) {
      Get.snackbar(
        'Verification Failed',
        e.message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Invalid OTP. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Signs out from Supabase, clears secure storage, and returns to [SignupScreen].
  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _supabase.auth.signOut();
      await StorageService.clear();
      cachedUser.clear();

      Get.offAll(() => const SignupScreen());
      Get.snackbar(
        'Logged Out',
        'You have been logged out successfully.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Logout failed: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
