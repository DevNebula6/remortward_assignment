part of 'user_details_bloc.dart';

sealed class UserDetailsEvent {
  const UserDetailsEvent();
}

final class UserDetailsSubmitted extends UserDetailsEvent {
  const UserDetailsSubmitted({
    required this.name,
    required this.email,
    required this.contact,
  });

  final String name;
  final String email;
  final String contact;
}
