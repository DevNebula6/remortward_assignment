part of 'export_bloc.dart';

sealed class ExportEvent {
  const ExportEvent();
}

final class ExportRequested extends ExportEvent {
  const ExportRequested();
}
