import '../../domain/entities/feedback_media.dart';

extension FeedbackMediaMapper on FeedbackMedia {
  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'type': type.name,
    'file_name': fileName,
    'uri': uri,
    'display_path': displayPath,
  };
}

FeedbackMedia feedbackMediaFromMap(Map<String, Object?> map) => FeedbackMedia(
  id: map['id'] as int?,
  type: MediaType.values.byName(map['type'] as String),
  fileName: map['file_name'] as String,
  uri: map['uri'] as String,
  displayPath: map['display_path'] as String,
);
