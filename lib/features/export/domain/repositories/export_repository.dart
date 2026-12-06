import 'package:equatable/equatable.dart';

class ExportResult extends Equatable {
  const ExportResult({required this.location, required this.entryCount});

  /// Where the CSV was saved, e.g. `Download/FeedbackCollector/Exports/x.csv`.
  final String location;
  final int entryCount;

  @override
  List<Object?> get props => [location, entryCount];
}

abstract interface class ExportRepository {
  Future<int> feedbackCount();

  /// Writes all feedback to a CSV in the Downloads folder.
  Future<ExportResult> exportCsv();
}
