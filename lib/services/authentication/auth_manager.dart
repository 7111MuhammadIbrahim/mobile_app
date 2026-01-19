import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'email_auth.dart';

/// Main authentication manager for the app
/// Handles user authentication and session management with SharedPreferences
class AuthManager {
  static final AuthManager _instance = AuthManager._internal();

  factory AuthManager() {
    return _instance;
  }

  AuthManager._internal();

  final EmailAuth _emailAuth = EmailAuth();
  late SharedPreferences _preferences;

  // SharedPreferences keys
  static const String _userEmailKey = 'user_email';
  static const String _userIdKey = 'user_id';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _rememberMeKey = 'remember_me';
  static const String _lastLoginEmailKey = 'last_login_email';

  /// Initialize AuthManager
  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
    await _restoreSession();
  }

  /// Sign up new user
  Future<void> signUp({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final userCredential = await _emailAuth.signUp(
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );

      await _saveUserSession(
        email: userCredential.user?.email ?? '',
        userId: userCredential.user?.uid ?? '',
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Sign in user
  Future<void> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final userCredential = await _emailAuth.signIn(
        email: email,
        password: password,
      );

      await _saveUserSession(
        email: userCredential.user?.email ?? '',
        userId: userCredential.user?.uid ?? '',
        rememberMe: rememberMe,
      );

      // Save last login email for next time
      await _preferences.setString(_lastLoginEmailKey, email);
    } catch (e) {
      rethrow;
    }
  }

  /// Sign out user
  Future<void> signOut() async {
    try {
      await _emailAuth.signOut();
      await _clearUserSession();
    } catch (e) {
      rethrow;
    }
  }

  /// Check if user is authenticated
  bool isAuthenticated() {
    return _preferences.getBool(_isLoggedInKey) ?? false;
  }

  /// Get current user email
  String? getCurrentUserEmail() {
    return _preferences.getString(_userEmailKey);
  }

  /// Get current user ID
  String? getCurrentUserId() {
    return _preferences.getString(_userIdKey);
  }

  /// Get last login email for auto-fill
  String? getLastLoginEmail() {
    return _preferences.getString(_lastLoginEmailKey);
  }

  /// Check if remember me was enabled
  bool isRememberMeEnabled() {
    return _preferences.getBool(_rememberMeKey) ?? false;
  }

  /// Get Firebase User object
  User? getFirebaseUser() {
    return _emailAuth.getCurrentUser();
  }

  /// Check if email is verified
  bool isEmailVerified() {
    return _emailAuth.isEmailVerified();
  }

  /// Send email verification
  Future<void> sendEmailVerification() async {
    try {
      await _emailAuth.sendEmailVerification();
    } catch (e) {
      rethrow;
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _emailAuth.resetPassword(email);
    } catch (e) {
      rethrow;
    }
  }

  /// Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      await _emailAuth.updatePassword(newPassword);
    } catch (e) {
      rethrow;
    }
  }

  /// Update email
  Future<void> updateEmail(String newEmail) async {
    try {
      await _emailAuth.updateEmail(newEmail);
      await _preferences.setString(_userEmailKey, newEmail);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      await _emailAuth.deleteAccount();
      await _clearUserSession();
    } catch (e) {
      rethrow;
    }
  }

  /// Get user ID token
  Future<String?> getUserIdToken() async {
    try {
      return await _emailAuth.getUserIdToken();
    } catch (e) {
      return null;
    }
  }

  /// Reload user data from Firebase
  Future<void> reloadUser() async {
    try {
      await _emailAuth.reloadUser();
    } catch (e) {
      rethrow;
    }
  }

  // ===== PRIVATE METHODS =====

  /// Save user session to SharedPreferences
  Future<void> _saveUserSession({
    required String email,
    required String userId,
    bool rememberMe = false,
  }) async {
    await Future.wait([
      _preferences.setBool(_isLoggedInKey, true),
      _preferences.setString(_userEmailKey, email),
      _preferences.setString(_userIdKey, userId),
      _preferences.setBool(_rememberMeKey, rememberMe),
    ]);
  }

  /// Clear user session from SharedPreferences
  Future<void> _clearUserSession() async {
    await Future.wait([
      _preferences.setBool(_isLoggedInKey, false),
      _preferences.remove(_userEmailKey),
      _preferences.remove(_userIdKey),
      _preferences.setBool(_rememberMeKey, false),
    ]);
  }

  /// Restore session if user was previously logged in with remember me enabled
  Future<void> _restoreSession() async {
    try {
      final isLoggedIn = _preferences.getBool(_isLoggedInKey) ?? false;
      final rememberMe = _preferences.getBool(_rememberMeKey) ?? false;
      final currentFirebaseUser = _emailAuth.getCurrentUser();

      // If Firebase still has a user but preferences say logged out, restore
      if (currentFirebaseUser != null && !isLoggedIn) {
        await _saveUserSession(
          email: currentFirebaseUser.email ?? '',
          userId: currentFirebaseUser.uid,
          rememberMe: rememberMe,
        );
      }

      // If preferences say logged in but no Firebase user, clear preferences
      if (currentFirebaseUser == null && isLoggedIn) {
        await _clearUserSession();
      }
    } catch (e) {
      // Silently fail on restore - not critical
    }
  }
}
