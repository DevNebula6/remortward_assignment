import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/services/scoped_storage_service.dart';
import '../../../../core/utils/file_stamp.dart';
import '../../../feedback/domain/repositories/feedback_repository.dart';
import '../../domain/repositories/export_repository.dart';
import '../feedback_csv.dart';

class ExportRepositoryImpl implements ExportRepository {
  const ExportRepositoryImpl(this._feedbackRepository, this._storage);

  final FeedbackRepository _feedbackRepository;
  final ScopedStorageService _storage;

  @override
  Future<int> feedbackCount() => _feedbackRepository.count();

  @override
  Future<ExportResult> exportCsv() async {
    final entries = await _feedbackRepository.getAll();
    final fileName = 'feedback_export_${fileStamp(DateTime.now())}.csv';

    final tempDir = await getTemporaryDirectory();
    final temp = File(p.join(tempDir.path, 'export_$fileName'));
    await temp.writeAsString(FeedbackCsv.build(entries), flush: true);

    try {
      final stored = await _storage.saveToDownloads(
        sourcePath: temp.path,
        fileName: fileName,
        subFolder: 'Exports',
      );
      return ExportResult(
        location: stored.displayPath,
        entryCount: entries.length,
      );
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }
}
