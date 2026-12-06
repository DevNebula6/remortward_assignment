import '../../domain/entities/feedback_user.dart';

extension FeedbackUserMapper on FeedbackUser {
  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'email': email,
    'contact': contact,
    'created_at': createdAt.toIso8601String(),
  };
}

FeedbackUser feedbackUserFromMap(Map<String, Object?> map) => FeedbackUser(
  id: map['id'] as int?,
  name: map['name'] as String,
  email: map['email'] as String,
  contact: map['contact'] as String,
  createdAt: DateTime.parse(map['created_at'] as String),
);
