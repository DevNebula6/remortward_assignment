import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/services/device_info_service.dart';
import '../../data/services/media_picker_service.dart';
import '../../domain/entities/feedback_entry.dart';
import '../../domain/entities/feedback_media.dart';
import '../../domain/entities/feedback_user.dart';
import '../../domain/repositories/feedback_repository.dart';

part 'feedback_flow_event.dart';
part 'feedback_flow_state.dart';

/// Holds the draft across User Details -> Bug Description -> Media and
/// submits it in one go, so nothing is saved for abandoned entries.
class FeedbackFlowBloc extends Bloc<FeedbackFlowEvent, FeedbackFlowState> {
  FeedbackFlowBloc({
    required this._repository,
    required this._mediaPicker,
    required this._deviceInfo,
  }) : super(const FeedbackFlowState()) {
    on<FeedbackFlowStarted>(_onStarted);
    on<UserDetailsSubmitted>(_onUserDetailsSubmitted);
    on<BugDescriptionUpdated>(_onBugDescriptionUpdated);
    on<MediaPickRequested>(_onMediaPickRequested);
    on<MediaRemoved>(_onMediaRemoved);
    on<FeedbackSubmitted>(_onSubmitted);
    on<FeedbackFlowReset>(_onReset);
  }

  static const maxAttachments = 10;

  final FeedbackRepository _repository;
  final MediaPickerService _mediaPicker;
  final DeviceInfoService _deviceInfo;

  Future<void> _onStarted(
    FeedbackFlowStarted event,
    Emitter<FeedbackFlowState> emit,
  ) async {
    final device = await _deviceInfo.describe();
    emit(
      state.copyWith(
        detectedDevice: device,
        userDevice: state.userDevice.isEmpty ? device : null,
      ),
    );
  }

  void _onUserDetailsSubmitted(
    UserDetailsSubmitted event,
    Emitter<FeedbackFlowState> emit,
  ) {
    emit(
      state.copyWith(
        user: FeedbackUser(
          name: event.name.trim(),
          email: event.email.trim(),
          contact: event.contact.trim(),
          createdAt: DateTime.now(),
        ),
      ),
    );
  }

  void _onBugDescriptionUpdated(
    BugDescriptionUpdated event,
    Emitter<FeedbackFlowState> emit,
  ) {
    emit(
      state.copyWith(
        title: event.title.trim(),
        description: event.description.trim(),
        userDevice: event.userDevice.trim(),
      ),
    );
  }

  Future<void> _onMediaPickRequested(
    MediaPickRequested event,
    Emitter<FeedbackFlowState> emit,
  ) async {
    if (!state.canAddMedia) return;
    emit(state.copyWith(isPicking: true, errorMessage: () => null));
    try {
      final remaining = maxAttachments - state.attachments.length;
      final picked = switch (event.source) {
        MediaPickSource.gallery => await _mediaPicker.pickFromGallery(
          limit: remaining > 1 ? remaining : null,
        ),
        MediaPickSource.cameraPhoto => [?await _mediaPicker.capturePhoto()],
        MediaPickSource.cameraVideo => [?await _mediaPicker.recordVideo()],
      };
      emit(
        state.copyWith(
          isPicking: false,
          attachments: [...state.attachments, ...picked.take(remaining)],
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isPicking: false,
          errorMessage: () =>
              'Could not add media. Check camera and '
              'storage permissions and try again.',
        ),
      );
    }
  }

  void _onMediaRemoved(MediaRemoved event, Emitter<FeedbackFlowState> emit) {
    emit(
      state.copyWith(
        attachments: [
          for (final a in state.attachments)
            if (a != event.attachment) a,
        ],
      ),
    );
  }

  Future<void> _onSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackFlowState> emit,
  ) async {
    final user = state.user;
    if (user == null || state.status == SubmissionStatus.submitting) return;

    emit(
      state.copyWith(
        status: SubmissionStatus.submitting,
        errorMessage: () => null,
      ),
    );
    try {
      final reportId = await _repository.submit(
        FeedbackSubmission(
          ownerName: event.ownerName,
          ownerEmail: event.ownerEmail,
          user: user,
          title: state.title,
          description: state.description,
          userDevice: state.userDevice,
          attachments: state.attachments,
        ),
      );
      emit(
        state.copyWith(
          status: SubmissionStatus.success,
          lastReportId: reportId,
        ),
      );
    } on AppException catch (e) {
      emit(
        state.copyWith(
          status: SubmissionStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SubmissionStatus.failure,
          errorMessage: () => 'Could not save feedback. Please try again.',
        ),
      );
    }
  }

  void _onReset(FeedbackFlowReset event, Emitter<FeedbackFlowState> emit) {
    emit(
      FeedbackFlowState(
        detectedDevice: state.detectedDevice,
        userDevice: state.detectedDevice,
      ),
    );
  }
}
