import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/auth_service.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController _passwordController = TextEditingController();
  String? _error;
  String? _success;
  bool _showForm = false;
  bool _isLoading = true;
  bool _isResetting = false; // Added to prevent double-click

  @override
  void initState() {
    super.initState();
    // We replace the old _checkRecoverySession with this new function
    _checkSessionAfterRedirect();
  }

  /// This function checks if Supabase successfully handled the redirect.
  /// When the page loads with a `code` in the URL, Supabase exchanges
  /// it for a session automatically. We just need to check if that
  /// session exists.
  Future<void> _checkSessionAfterRedirect() async {
    // Give Supabase a moment to handle the redirect and establish a session
    await Future.delayed(const Duration(milliseconds: 500));

    // Check if a session now exists
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      // If a session exists, the user is authenticated and can change their password.
      setState(() {
        _showForm = true;
        _isLoading = false;
      });
    } else {
      // If there's no session, check if Supabase put an error in the URL
      final uri = Uri.base;
      final data = uri.fragment.isNotEmpty
          ? Uri.splitQueryString(uri.fragment)
          : uri.queryParameters;

      String errorMessage = 'Invalid or expired recovery link.';
      if (data['error_description'] != null) {
        errorMessage = data['error_description']!.replaceAll('+', ' ');
      } else if (data['code'] == null) {
        // No code and no session means the link is bad
        errorMessage = 'Invalid recovery link. No code found.';
      }
      // If a code was present but session is null, Supabase failed to exchange it.
      // This usually means it's expired or already used.

      setState(() {
        _error = errorMessage;
        _isLoading = false;
        _showForm = false;
      });
    }
  }

  // This was the old function, which was based on the wrong logic
  // We don't need it anymore.
  /*
  Future<void> _checkRecoverySession() async {
    try {
      final uri = Uri.base;
      final data = uri.fragment.isNotEmpty
          ? Uri.splitQueryString(uri.fragment)
          : uri.queryParameters;

      debugPrint('📧 Recovery URL data: $data');

      // Check for a valid code first
      if (data['code'] != null) {
        setState(() {
          _showForm = true;
          _isLoading = false;
        });
      } else {
        // ✅ NEW: Check for an error message from Supabase in the URL
        String errorMessage = 'Invalid or expired recovery link.';
        if (data['error_description'] != null) {
          // Clean up the URL-encoded message (e.g., "Email+link..." -> "Email link...")
          errorMessage = data['error_description']!.replaceAll('+', ' ');
        }

        setState(() {
          _error = errorMessage; // Show the real error
          _isLoading = false;
          _showForm = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error processing recovery link: $e';
        _isLoading = false;
      });
    }
  }
  */

  Future<void> _resetPassword() async {
    if (_isResetting) return; // Prevent multiple submissions

    // Add password validation
    if (_passwordController.text.trim().isEmpty) {
      setState(() {
        _error = 'Password cannot be empty.';
      });
      return;
    }

    // You might want to add a length check too
    if (_passwordController.text.trim().length < 6) {
      setState(() {
        _error = 'Password must be at least 6 characters.';
      });
      return;
    }

    try {
      setState(() {
        _error = null;
        _success = null;
        _isResetting = true; // Start loading
      });

      // ✅ FIX: The user is ALREADY authenticated because Supabase handled
      // the redirect. We DO NOT need to call verifyOTP or parse the URL.
      // We just update the password for the active session.
      await authService.changePassword(_passwordController.text.trim());

      setState(() {
        _success = '✅ Password changed successfully!';
        _showForm = false;
      });

      // Navigate to login after successful password reset
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          context.go('/login');
        }
      });
    } catch (e) {
      setState(() => _error = '❌ Failed to reset password: $e');
    } finally {
      // Always stop loading, whether success or error
      if (mounted) {
        setState(() => _isResetting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _showForm
                ? Column(
                    children: [
                      Text(
                        'Enter your new password',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'New Password',
                          border: OutlineInputBorder(),
                          hintText: 'Enter at least 6 characters',
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed:
                            _isResetting ? null : _resetPassword, // Disable button while loading
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: _isResetting
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Update Password'),
                      ),
                      if (_success != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            _success!,
                            style: const TextStyle(color: Colors.green),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        if (_error != null)
                          Text(
                            _error!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => context.go('/forgot-password'),
                          child: const Text('Request New Reset Link'),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          child: const Text('Back to Login'),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}

