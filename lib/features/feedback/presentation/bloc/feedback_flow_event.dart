part of 'feedback_flow_bloc.dart';

sealed class FeedbackFlowEvent {
  const FeedbackFlowEvent();
}

/// Loads defaults (e.g. this device's description); dispatched once.
final class FeedbackFlowStarted extends FeedbackFlowEvent {
  const FeedbackFlowStarted();
}

final class UserDetailsSubmitted extends FeedbackFlowEvent {
  const UserDetailsSubmitted({
    required this.name,
    required this.email,
    required this.contact,
  });

  final String name;
  final String email;
  final String contact;
}

/// Stores the bug description draft (on "Next" and when navigating back).
final class BugDescriptionUpdated extends FeedbackFlowEvent {
  const BugDescriptionUpdated({
    required this.title,
    required this.description,
    required this.userDevice,
  });

  final String title;
  final String description;
  final String userDevice;
}

enum MediaPickSource { gallery, cameraPhoto, cameraVideo }

final class MediaPickRequested extends FeedbackFlowEvent {
  const MediaPickRequested(this.source);

  final MediaPickSource source;
}

final class MediaRemoved extends FeedbackFlowEvent {
  const MediaRemoved(this.attachment);

  final MediaAttachment attachment;
}

final class FeedbackSubmitted extends FeedbackFlowEvent {
  const FeedbackSubmitted({required this.ownerName, required this.ownerEmail});

  final String? ownerName;
  final String ownerEmail;
}

/// Clears the draft so a new entry can be collected.
final class FeedbackFlowReset extends FeedbackFlowEvent {
  const FeedbackFlowReset();
}
