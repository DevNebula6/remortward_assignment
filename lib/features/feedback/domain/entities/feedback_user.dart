import 'package:equatable/equatable.dart';

/// The person giving feedback (not the device owner).
class FeedbackUser extends Equatable {
  const FeedbackUser({
    this.id,
    required this.name,
    required this.email,
    required this.contact,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String email;
  final String contact;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, name, email, contact, createdAt];
}
