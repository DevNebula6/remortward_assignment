import '../entities/feedback_entry.dart';

abstract interface class FeedbackRepository {
  /// Copies the attachments to shared storage and saves the feedback, its user
  /// and media links locally. Returns the new report number.
  Future<int> submit(FeedbackSubmission submission);

  /// All saved feedback, oldest first.
  Future<List<FeedbackEntry>> getAll();

  Future<int> count();
}
