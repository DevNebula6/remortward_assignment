import '../../../../core/error/app_exception.dart';
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// Emits the current user on listen, then on every sign-in / sign-out.
  Stream<AppUser?> get authStateChanges;

  /// Signs in with Google. Throws [SignInCancelledException] if the user backs
  /// out, or [AppException] for any other failure (including a Google account
  /// that is not this device's owner).
  Future<AppUser> signInWithGoogle();

  Future<void> signOut();
}

class SignInCancelledException extends AppException {
  const SignInCancelledException() : super('Sign-in cancelled');
}
