part of 'export_bloc.dart';

enum ExportStatus { idle, authenticating, exporting, success, failure }

final class ExportState extends Equatable {
  const ExportState({this.status = ExportStatus.idle, this.message});

  final ExportStatus status;

  /// Result or error text for [ExportStatus.success] / [ExportStatus.failure].
  final String? message;

  bool get isBusy =>
      status == ExportStatus.authenticating || status == ExportStatus.exporting;

  @override
  List<Object?> get props => [status, message];
}
