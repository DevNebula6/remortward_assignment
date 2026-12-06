import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/services/biometric_service.dart';
import '../../domain/repositories/export_repository.dart';

part 'export_event.dart';
part 'export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc({required this._repository, required this._biometric})
    : super(const ExportState()) {
    on<ExportRequested>(_onExportRequested);
  }

  final ExportRepository _repository;
  final BiometricService _biometric;

  Future<void> _onExportRequested(
    ExportRequested event,
    Emitter<ExportState> emit,
  ) async {
    if (state.isBusy) return;
    // Reset first so a repeated result (e.g. the same error) is shown again.
    emit(const ExportState());
    try {
      if (await _repository.feedbackCount() == 0) {
        emit(
          const ExportState(
            status: ExportStatus.failure,
            message: 'No feedback collected yet.',
          ),
        );
        return;
      }

      emit(const ExportState(status: ExportStatus.authenticating));
      final verified = await _biometric.authenticate(
        'Confirm it is you to export feedback',
      );
      if (!verified) {
        emit(const ExportState());
        return;
      }

      emit(const ExportState(status: ExportStatus.exporting));
      final result = await _repository.exportCsv();
      emit(
        ExportState(
          status: ExportStatus.success,
          message:
              'Exported ${result.entryCount} '
              '${result.entryCount == 1 ? 'entry' : 'entries'} to '
              '${result.location}',
        ),
      );
    } on AppException catch (e) {
      emit(ExportState(status: ExportStatus.failure, message: e.message));
    } catch (_) {
      emit(
        const ExportState(
          status: ExportStatus.failure,
          message: 'Export failed. Please try again.',
        ),
      );
    }
  }
}
