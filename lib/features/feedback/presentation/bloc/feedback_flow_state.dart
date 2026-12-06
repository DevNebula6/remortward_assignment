part of 'feedback_flow_bloc.dart';

enum SubmissionStatus { idle, submitting, success, failure }

final class FeedbackFlowState extends Equatable {
  const FeedbackFlowState({
    this.user,
    this.title = '',
    this.description = '',
    this.userDevice = '',
    this.detectedDevice = '',
    this.attachments = const [],
    this.isPicking = false,
    this.status = SubmissionStatus.idle,
    this.errorMessage,
    this.lastReportId,
  });

  final FeedbackUser? user;
  final String title;
  final String description;
  final String userDevice;

  /// This device's description, used as the default for [userDevice].
  final String detectedDevice;
  final List<MediaAttachment> attachments;
  final bool isPicking;
  final SubmissionStatus status;
  final String? errorMessage;

  /// Number of the report just filed, shown on the reporter's copy.
  final int? lastReportId;

  bool get canAddMedia =>
      attachments.length < FeedbackFlowBloc.maxAttachments && !isPicking;

  FeedbackFlowState copyWith({
    FeedbackUser? user,
    String? title,
    String? description,
    String? userDevice,
    String? detectedDevice,
    List<MediaAttachment>? attachments,
    bool? isPicking,
    SubmissionStatus? status,
    String? Function()? errorMessage,
    int? lastReportId,
  }) {
    return FeedbackFlowState(
      user: user ?? this.user,
      title: title ?? this.title,
      description: description ?? this.description,
      userDevice: userDevice ?? this.userDevice,
      detectedDevice: detectedDevice ?? this.detectedDevice,
      attachments: attachments ?? this.attachments,
      isPicking: isPicking ?? this.isPicking,
      status: status ?? this.status,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      lastReportId: lastReportId ?? this.lastReportId,
    );
  }

  @override
  List<Object?> get props => [
    user,
    title,
    description,
    userDevice,
    detectedDevice,
    attachments,
    isPicking,
    status,
    errorMessage,
    lastReportId,
  ];
}
