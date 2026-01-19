import 'package:firebase_auth/firebase_auth.dart';
import 'auth_exceptions.dart';

/// Firebase email authentication service
class EmailAuth {
  static final EmailAuth _instance = EmailAuth._internal();

  factory EmailAuth() {
    return _instance;
  }

  EmailAuth._internal();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  /// Sign up with email and password
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      // Validate inputs
      _validateEmail(email);
      _validatePassword(password, confirmPassword);

      // Create user
      UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

      // Send verification email
      await userCredential.user?.sendEmailVerification();

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Sign in with email and password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _validateEmail(email);

      if (password.isEmpty) {
        throw AuthException(message: 'Password cannot be empty');
      }

      UserCredential userCredential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email.trim(), password: password);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      _validateEmail(email);

      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      final user = _firebaseAuth.currentUser;

      if (user == null) {
        throw AuthException(message: 'No user is currently signed in');
      }

      _validatePasswordStrength(newPassword);

      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Update email
  Future<void> updateEmail(String newEmail) async {
    try {
      _validateEmail(newEmail);

      final user = _firebaseAuth.currentUser;

      if (user == null) {
        throw AuthException(message: 'No user is currently signed in');
      }

      await user.verifyBeforeUpdateEmail(newEmail.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Send email verification
  Future<void> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;

      if (user == null) {
        throw AuthException(message: 'No user is currently signed in');
      }

      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Get current user
  User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  /// Check if user is authenticated
  bool isUserAuthenticated() {
    return _firebaseAuth.currentUser != null;
  }

  /// Check if user email is verified
  bool isEmailVerified() {
    return _firebaseAuth.currentUser?.emailVerified ?? false;
  }

  /// Get user ID token
  Future<String?> getUserIdToken() async {
    try {
      return await _firebaseAuth.currentUser?.getIdToken();
    } catch (e) {
      return null;
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      final user = _firebaseAuth.currentUser;

      if (user == null) {
        throw AuthException(message: 'No user is currently signed in');
      }

      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Reload user data
  Future<void> reloadUser() async {
    try {
      await _firebaseAuth.currentUser?.reload();
    } catch (e) {
      throw UnknownAuthException(e.toString());
    }
  }

  /// Validate email format
  void _validateEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email.trim())) {
      throw InvalidEmailException();
    }
  }

  /// Validate password strength
  void _validatePasswordStrength(String password) {
    if (password.length < 8) {
      throw WeakPasswordException();
    }

    final hasUpperCase = password.contains(RegExp(r'[A-Z]'));
    final hasLowerCase = password.contains(RegExp(r'[a-z]'));
    final hasDigits = password.contains(RegExp(r'[0-9]'));

    if (!hasUpperCase || !hasLowerCase || !hasDigits) {
      throw WeakPasswordException();
    }
  }

  /// Validate password and confirm password match
  void _validatePassword(String password, String confirmPassword) {
    _validatePasswordStrength(password);

    if (password != confirmPassword) {
      throw AuthException(message: 'Passwords do not match');
    }
  }

  /// Handle Firebase Auth exceptions
  AuthException _handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return InvalidEmailException();
      case 'weak-password':
        return WeakPasswordException();
      case 'user-not-found':
        return UserNotFoundException();
      case 'wrong-password':
        return WrongPasswordException();
      case 'email-already-in-use':
        return EmailAlreadyInUseException();
      case 'user-disabled':
        return UserDisabledException();
      case 'too-many-requests':
        return TooManyRequestsException();
      case 'network-request-failed':
        return NetworkException();
      default:
        return UnknownAuthException(e.code);
    }
  }
}
