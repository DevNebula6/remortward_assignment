import '../../../../core/database/database_service.dart';
import '../../domain/entities/feedback_user.dart';
import '../../domain/repositories/feedback_user_repository.dart';
import '../models/feedback_user_model.dart';

class FeedbackUserRepositoryImpl implements FeedbackUserRepository {
  const FeedbackUserRepositoryImpl(this._db);

  final DatabaseService _db;

  @override
  Future<FeedbackUser> save(FeedbackUser user) async {
    final id = await _db.insert(
      DatabaseService.feedbackUsersTable,
      user.toMap(),
    );
    return feedbackUserFromMap({...user.toMap(), 'id': id});
  }
}
