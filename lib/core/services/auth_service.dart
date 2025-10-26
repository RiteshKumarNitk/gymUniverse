import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';


class AuthService {
  final SupabaseClient client = Supabase.instance.client;

  // ------------------ Login ------------------
  Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // ------------------ Sign Up ------------------
  Future<AuthResponse> signUp(
      String email, String password, String fullName, String phone) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'phone': phone},
    );
  }

  // ------------------ Send Reset Password Email ------------------
  Future<void> resetPassword(String email) async {
    try {
      await client.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb
            ? 'http://localhost:3000/reset-password' // For web
            : 'io.supabase.flutterdemo://reset-password', // For mobile - adjust to your app
      );
      debugPrint('✅ Password reset email sent to $email');
    } catch (e) {
      debugPrint('❌ Error sending reset email: $e');
      rethrow;
    }
  }

  // ------------------ Restore Recovery Session (after clicking reset link) ------------------
  Future<bool> restoreRecoverySessionFromUrl() async {
    try {
      final uri = Uri.base;
      final data = uri.fragment.isNotEmpty
          ? Uri.splitQueryString(uri.fragment)
          : uri.queryParameters;

      debugPrint('🔗 Recovery URL Parameters: $data');

      // ✅ FIX 1: Only check for 'code'. 'type' is no longer sent.
      if (data['code'] != null) {
        // Use the code to verify and restore session
        final response = await client.auth.verifyOTP(
          token: data['code']!,
          type: OtpType.recovery,
          // ✅ FIX 2: Remove 'email'. It is not required with the PKCE code.
          // email: data['email'] ?? '',
        );

        if (response.session != null) {
          debugPrint('✅ Recovery session restored successfully');
          return true;
        }
      }

      debugPrint('❌ No valid recovery parameters found');
      return false;
    } catch (e) {
      debugPrint('❌ Error restoring recovery session: $e');
      return false;
    }
  }

  // ------------------ Change Password (after verified) ------------------
  Future<void> changePassword(String newPassword) async {
    try {
      await client.auth.updateUser(UserAttributes(password: newPassword));
      debugPrint('✅ Password changed successfully');
    } catch (e) {
      debugPrint('❌ Error changing password: $e');
      rethrow;
    }
  }

  // ------------------ Sign Out ------------------
  Future<void> signOut() async {
    await client.auth.signOut();
  }

  // ------------------ Current User ------------------
  User? get currentUser => client.auth.currentUser;
}

final authService = AuthService();
