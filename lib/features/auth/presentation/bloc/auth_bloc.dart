import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/services/biometric_service.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._authRepository, this._biometric) : super(const AuthState()) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<AuthGoogleSignInRequested>(_onGoogleSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  final AuthRepository _authRepository;
  final BiometricService _biometric;

  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) {
    return emit.onEach<AppUser?>(
      _authRepository.authStateChanges,
      onData: (user) => emit(
        state.copyWith(
          status: user == null
              ? AuthStatus.unauthenticated
              : AuthStatus.authenticated,
          user: () => user,
          isSigningIn: false,
        ),
      ),
    );
  }

  Future<void> _onGoogleSignInRequested(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isSigningIn: true, errorMessage: () => null));
    try {
      await _authRepository.signInWithGoogle();
      // The auth stream moves the state to authenticated.
    } on SignInCancelledException {
      emit(state.copyWith(isSigningIn: false));
    } on AppException catch (e) {
      emit(state.copyWith(isSigningIn: false, errorMessage: () => e.message));
    } catch (_) {
      emit(
        state.copyWith(
          isSigningIn: false,
          errorMessage: () => 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  /// The phone is handed to strangers, so signing out needs the owner's
  /// fingerprint / device credential, the same as exporting.
  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(errorMessage: () => null));
    try {
      final verified = await _biometric.authenticate(
        'Confirm it is you to sign out',
      );
      if (verified) await _authRepository.signOut();
    } on AppException catch (e) {
      emit(state.copyWith(errorMessage: () => e.message));
    }
  }
}
