import 'package:local_auth/local_auth.dart';

import '../error/app_exception.dart';

/// Confirms the device owner with fingerprint / face, or the device
/// PIN / pattern / password as a fallback.
class BiometricService {
  const BiometricService(this._localAuth);

  final LocalAuthentication _localAuth;

  static const _noLockMessage =
      'Set up a screen lock (fingerprint, PIN or password) to export data.';

  /// Returns `false` if the owner cancels; throws [AppException] if
  /// authentication is not possible on this device.
  Future<bool> authenticate(String reason) async {
    if (!await _localAuth.isDeviceSupported()) {
      throw const AppException(_noLockMessage);
    }
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      switch (e.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.timeout:
          return false;
        case LocalAuthExceptionCode.noCredentialsSet:
          throw const AppException(_noLockMessage);
        default:
          throw AppException(e.description ?? 'Authentication failed');
      }
    }
  }
}
