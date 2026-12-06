part of 'user_details_bloc.dart';

enum UserDetailsStatus { initial, submitting, success, failure }

final class UserDetailsState extends Equatable {
  const UserDetailsState({
    this.status = UserDetailsStatus.initial,
    this.user,
    this.errorMessage,
  });

  final UserDetailsStatus status;
  final FeedbackUser? user;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, user, errorMessage];
}
