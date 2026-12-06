import 'package:equatable/equatable.dart';

enum MediaType { image, video }

/// A file picked by the user but not yet saved to shared storage.
class MediaAttachment extends Equatable {
  const MediaAttachment({required this.path, required this.type});

  final String path;
  final MediaType type;

  @override
  List<Object?> get props => [path, type];
}

/// A media file saved to Downloads and linked to a feedback entry.
class FeedbackMedia extends Equatable {
  const FeedbackMedia({
    this.id,
    required this.type,
    required this.fileName,
    required this.uri,
    required this.displayPath,
  });

  final int? id;
  final MediaType type;
  final String fileName;
  final String uri;
  final String displayPath;

  @override
  List<Object?> get props => [id, type, fileName, uri, displayPath];
}
