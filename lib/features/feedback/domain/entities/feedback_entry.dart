import 'package:equatable/equatable.dart';

import 'feedback_media.dart';
import 'feedback_user.dart';

/// A saved piece of feedback, as read back for export.
class FeedbackEntry extends Equatable {
  const FeedbackEntry({
    required this.id,
    required this.ownerName,
    required this.ownerEmail,
    required this.user,
    required this.title,
    required this.description,
    required this.userDevice,
    required this.media,
    required this.createdAt,
  });

  final int id;
  final String? ownerName;
  final String ownerEmail;
  final FeedbackUser user;
  final String title;
  final String description;
  final String userDevice;
  final List<FeedbackMedia> media;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    ownerName,
    ownerEmail,
    user,
    title,
    description,
    userDevice,
    media,
    createdAt,
  ];
}

/// Everything collected across the feedback flow, ready to be saved.
class FeedbackSubmission extends Equatable {
  const FeedbackSubmission({
    required this.ownerName,
    required this.ownerEmail,
    required this.user,
    required this.title,
    required this.description,
    required this.userDevice,
    required this.attachments,
  });

  final String? ownerName;
  final String ownerEmail;
  final FeedbackUser user;
  final String title;
  final String description;
  final String userDevice;
  final List<MediaAttachment> attachments;

  @override
  List<Object?> get props => [
    ownerName,
    ownerEmail,
    user,
    title,
    description,
    userDevice,
    attachments,
  ];
}
