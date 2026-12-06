import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

import '../error/app_exception.dart';

class StoredFile extends Equatable {
  const StoredFile({
    required this.name,
    required this.uri,
    required this.displayPath,
  });

  final String name;

  /// MediaStore content URI (or file URI on Android 9 and below).
  final String uri;

  /// Human-readable location, e.g. `Download/FeedbackCollector/Media/a.jpg`.
  final String displayPath;

  @override
  List<Object?> get props => [name, uri, displayPath];
}

/// Saves files into the public Downloads folder through MediaStore.
///
/// The native side lives in `ScopedStorageHandler.kt`.
class ScopedStorageService {
  static const appFolder = 'FeedbackCollector';
  static const _channel = MethodChannel('feedback_app/scoped_storage');

  /// MediaStore Downloads collection exists from Android 10 (API 29).
  static const _mediaStoreMinSdk = 29;

  static const _mimeTypes = {
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.png': 'image/png',
    '.gif': 'image/gif',
    '.webp': 'image/webp',
    '.heic': 'image/heic',
    '.mp4': 'video/mp4',
    '.mov': 'video/quicktime',
    '.3gp': 'video/3gpp',
    '.mkv': 'video/x-matroska',
    '.webm': 'video/webm',
    '.csv': 'text/csv',
  };

  int? _sdkInt;

  Future<StoredFile> saveToDownloads({
    required String sourcePath,
    required String fileName,
    required String subFolder,
  }) async {
    await _ensureLegacyPermission();

    final relativeDir = '$appFolder/$subFolder';
    try {
      final result = await _channel.invokeMapMethod<String, String>(
        'saveToDownloads',
        {
          'sourcePath': sourcePath,
          'fileName': fileName,
          'relativeDir': relativeDir,
          'mimeType':
              _mimeTypes[p.extension(fileName).toLowerCase()] ??
              'application/octet-stream',
        },
      );
      final name = result!['name']!;
      return StoredFile(
        name: name,
        uri: result['uri']!,
        displayPath: 'Download/$relativeDir/$name',
      );
    } on PlatformException catch (e) {
      throw AppException(e.message ?? 'Could not save $fileName to Downloads');
    }
  }

  /// Android 9 and below have no MediaStore Downloads collection, so files are
  /// written directly, which needs the storage permission.
  Future<void> _ensureLegacyPermission() async {
    final sdkInt = _sdkInt ??= await _channel.invokeMethod<int>('sdkInt') ?? 0;
    if (sdkInt >= _mediaStoreMinSdk) return;
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      throw const AppException(
        'Storage permission is needed to save files to Downloads.',
      );
    }
  }
}
