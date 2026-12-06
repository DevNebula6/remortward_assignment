import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/device_owner_local_data_source.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this._firebaseAuth,
    required this._googleSignIn,
    required this._ownerDataSource,
  });

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final DeviceOwnerLocalDataSource _ownerDataSource;

  Future<void>? _googleInit;

  @override
  Stream<AppUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map((user) => user?.toAppUser());

  @override
  Future<AppUser> signInWithGoogle() async {
    try {
      await (_googleInit ??= _googleSignIn.initialize());
      final account = await _googleSignIn.authenticate();

      // Reject other accounts before they ever reach Firebase.
      final ownerEmail = await _ownerDataSource.getOwnerEmail();
      if (ownerEmail != null && ownerEmail != account.email) {
        await _googleSignIn.signOut();
        throw AppException(
          'This device is registered to $ownerEmail. '
          'Only the device owner can use this app.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
      final result = await _firebaseAuth.signInWithCredential(credential);
      final user = result.user!.toAppUser();

      if (ownerEmail == null) await _ownerDataSource.saveOwner(user);
      return user;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const SignInCancelledException();
      }
      throw AppException(e.description ?? 'Google sign-in failed');
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Authentication failed');
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
  }
}

extension on User {
  AppUser toAppUser() => AppUser(
    uid: uid,
    email: email ?? '',
    displayName: displayName,
    photoUrl: photoURL,
  );
}
