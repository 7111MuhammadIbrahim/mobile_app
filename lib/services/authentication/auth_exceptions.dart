/// Custom exceptions for authentication errors
class AuthException implements Exception {
  final String message;
  final String? code;

  AuthException({required this.message, this.code});

  @override
  String toString() => message;
}

class InvalidEmailException extends AuthException {
  InvalidEmailException()
    : super(message: 'Invalid email address format', code: 'invalid-email');
}

class WeakPasswordException extends AuthException {
  WeakPasswordException()
    : super(
        message:
            'Password is too weak. Use at least 8 characters with uppercase, lowercase, and numbers',
        code: 'weak-password',
      );
}

class UserNotFoundException extends AuthException {
  UserNotFoundException()
    : super(
        message: 'No account found with this email',
        code: 'user-not-found',
      );
}

class WrongPasswordException extends AuthException {
  WrongPasswordException()
    : super(message: 'Incorrect password', code: 'wrong-password');
}

class EmailAlreadyInUseException extends AuthException {
  EmailAlreadyInUseException()
    : super(
        message: 'An account with this email already exists',
        code: 'email-already-in-use',
      );
}

class UserDisabledException extends AuthException {
  UserDisabledException()
    : super(message: 'This account has been disabled', code: 'user-disabled');
}

class TooManyRequestsException extends AuthException {
  TooManyRequestsException()
    : super(
        message: 'Too many login attempts. Please try again later',
        code: 'too-many-requests',
      );
}

class NetworkException extends AuthException {
  NetworkException()
    : super(
        message: 'Network error. Please check your connection',
        code: 'network-error',
      );
}

class UnknownAuthException extends AuthException {
  UnknownAuthException(String code)
    : super(message: 'Authentication error: $code', code: code);
}
