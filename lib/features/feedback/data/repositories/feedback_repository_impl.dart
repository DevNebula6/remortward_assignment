import 'package:path/path.dart' as p;

import '../../../../core/database/database_service.dart';
import '../../../../core/services/scoped_storage_service.dart';
import '../../../../core/utils/file_stamp.dart';
import '../../domain/entities/feedback_entry.dart';
import '../../domain/entities/feedback_media.dart';
import '../../domain/entities/feedback_user.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../models/feedback_media_model.dart';
import '../models/feedback_user_model.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  const FeedbackRepositoryImpl(this._db, this._storage);

  final DatabaseService _db;
  final ScopedStorageService _storage;

  static const _mediaFolder = 'Media';

  @override
  Future<int> submit(FeedbackSubmission submission) async {
    final now = DateTime.now();
    final stamp = fileStamp(now);

    final media = <FeedbackMedia>[];
    for (final (index, attachment) in submission.attachments.indexed) {
      final extension = p.extension(attachment.path);
      final stored = await _storage.saveToDownloads(
        sourcePath: attachment.path,
        fileName: 'feedback_${stamp}_${index + 1}$extension',
        subFolder: _mediaFolder,
      );
      media.add(
        FeedbackMedia(
          type: attachment.type,
          fileName: stored.name,
          uri: stored.uri,
          displayPath: stored.displayPath,
        ),
      );
    }

    return _db.insertFeedback(
      user: submission.user.toMap(),
      feedback: {
        'owner_name': submission.ownerName,
        'owner_email': submission.ownerEmail,
        'title': submission.title,
        'description': submission.description,
        'user_device': submission.userDevice,
        'created_at': now.toIso8601String(),
      },
      media: [for (final item in media) item.toMap()],
    );
  }

  @override
  Future<List<FeedbackEntry>> getAll() async {
    final rows = await _db.queryFeedbackWithUsers();
    final mediaRows = await _db.query(
      DatabaseService.feedbackMediaTable,
      orderBy: 'id ASC',
    );

    final mediaByFeedback = <int, List<FeedbackMedia>>{};
    for (final row in mediaRows) {
      mediaByFeedback
          .putIfAbsent(row['feedback_id'] as int, () => [])
          .add(feedbackMediaFromMap(row));
    }

    return [
      for (final row in rows)
        FeedbackEntry(
          id: row['id'] as int,
          ownerName: row['owner_name'] as String?,
          ownerEmail: row['owner_email'] as String,
          user: FeedbackUser(
            id: row['user_id'] as int,
            name: row['user_name'] as String,
            email: row['user_email'] as String,
            contact: row['user_contact'] as String,
            createdAt: DateTime.parse(row['user_created_at'] as String),
          ),
          title: row['title'] as String,
          description: row['description'] as String,
          userDevice: row['user_device'] as String,
          media: mediaByFeedback[row['id']] ?? const [],
          createdAt: DateTime.parse(row['created_at'] as String),
        ),
    ];
  }

  @override
  Future<int> count() => _db.count(DatabaseService.feedbackTable);
}
