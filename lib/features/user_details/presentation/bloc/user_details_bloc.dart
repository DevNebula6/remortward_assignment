import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/feedback_user.dart';
import '../../domain/repositories/feedback_user_repository.dart';

part 'user_details_event.dart';
part 'user_details_state.dart';

class UserDetailsBloc extends Bloc<UserDetailsEvent, UserDetailsState> {
  UserDetailsBloc(this._repository) : super(const UserDetailsState()) {
    on<UserDetailsSubmitted>(_onSubmitted);
  }

  final FeedbackUserRepository _repository;

  Future<void> _onSubmitted(
    UserDetailsSubmitted event,
    Emitter<UserDetailsState> emit,
  ) async {
    emit(const UserDetailsState(status: UserDetailsStatus.submitting));
    try {
      final saved = await _repository.save(
        FeedbackUser(
          name: event.name.trim(),
          email: event.email.trim(),
          contact: event.contact.trim(),
          createdAt: DateTime.now(),
        ),
      );
      emit(UserDetailsState(status: UserDetailsStatus.success, user: saved));
    } catch (_) {
      emit(
        const UserDetailsState(
          status: UserDetailsStatus.failure,
          errorMessage: 'Could not save details. Please try again.',
        ),
      );
    }
  }
}
