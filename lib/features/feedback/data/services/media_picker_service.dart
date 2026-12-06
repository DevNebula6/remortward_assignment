import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/feedback_media.dart';

class MediaPickerService {
  const MediaPickerService(this._picker);

  final ImagePicker _picker;

  static const _videoExtensions = {'.mp4', '.mov', '.3gp', '.mkv', '.webm'};

  Future<List<MediaAttachment>> pickFromGallery({int? limit}) async {
    final files = await _picker.pickMultipleMedia(limit: limit);
    return files.map(_toAttachment).toList();
  }

  Future<MediaAttachment?> capturePhoto() async {
    final file = await _picker.pickImage(source: ImageSource.camera);
    return file == null ? null : _toAttachment(file);
  }

  Future<MediaAttachment?> recordVideo() async {
    final file = await _picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(minutes: 2),
    );
    return file == null
        ? null
        : MediaAttachment(path: file.path, type: MediaType.video);
  }

  MediaAttachment _toAttachment(XFile file) {
    final isVideo =
        (file.mimeType?.startsWith('video/') ?? false) ||
        _videoExtensions.contains(p.extension(file.path).toLowerCase());
    return MediaAttachment(
      path: file.path,
      type: isVideo ? MediaType.video : MediaType.image,
    );
  }
}
