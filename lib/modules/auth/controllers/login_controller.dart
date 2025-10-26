import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../models/user_model.dart';

class LoginController extends ChangeNotifier {
  bool isLoading = false;
  String? error;

  Future<UserModel?> signIn(String email, String password) async {
    try {
      isLoading = true;
      notifyListeners();

      final res = await authService.signIn(email, password);
      final user = res.user;
      if (user == null) return null;

      final userData = UserModel(
        id: user.id,
        email: user.email ?? '',
        fullName: user.userMetadata?['full_name'],
      );

      return userData;
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
Future<UserModel?> signUp(String email, String password, String fullName) async {
  try {
    isLoading = true;
    notifyListeners();

    // ✅ Pass empty string for phone for now
    final res = await authService.signUp(email, password, fullName, '');
    final user = res.user;
    if (user == null) return null;

    return UserModel(
      id: user.id,
      email: user.email ?? '',
      fullName: fullName,
    );
  } catch (e) {
    error = e.toString();
    rethrow;
  } finally {
    isLoading = false;
    notifyListeners();
  }
}


  void signOut() async {
    await authService.signOut();
  }
}
