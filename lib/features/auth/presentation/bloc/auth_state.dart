part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isSigningIn = false,
    this.errorMessage,
  });

  final AuthStatus status;
  final AppUser? user;
  final bool isSigningIn;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? Function()? user,
    bool? isSigningIn,
    String? Function()? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user != null ? user() : this.user,
      isSigningIn: isSigningIn ?? this.isSigningIn,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, isSigningIn, errorMessage];
}
