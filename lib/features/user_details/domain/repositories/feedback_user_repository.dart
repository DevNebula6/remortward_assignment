import '../entities/feedback_user.dart';

abstract interface class FeedbackUserRepository {
  /// Saves [user] and returns it with its generated id.
  Future<FeedbackUser> save(FeedbackUser user);
}
