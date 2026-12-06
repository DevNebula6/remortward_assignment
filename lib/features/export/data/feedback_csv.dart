import '../../feedback/domain/entities/feedback_entry.dart';

/// Builds the export CSV in the column layout required by the brief.
abstract final class FeedbackCsv {
  static const headers = [
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device',
    'Description and Media Links',
  ];

  /// UTF-8 BOM so spreadsheet apps detect the encoding.
  static const _bom = '﻿';

  static String build(List<FeedbackEntry> entries) {
    final rows = [
      headers,
      for (final entry in entries)
        [
          _owner(entry),
          'Name: ${entry.user.name}\n'
              'Email: ${entry.user.email}\n'
              'Contact: ${entry.user.contact}',
          entry.title,
          entry.userDevice,
          _descriptionWithMedia(entry),
        ],
    ];
    return _bom + rows.map((row) => row.map(_escape).join(',')).join('\r\n');
  }

  static String _owner(FeedbackEntry entry) {
    final name = entry.ownerName;
    return name == null || name.isEmpty
        ? entry.ownerEmail
        : '$name (${entry.ownerEmail})';
  }

  static String _descriptionWithMedia(FeedbackEntry entry) {
    if (entry.media.isEmpty) return entry.description;
    final links = entry.media.map((m) => m.displayPath).join('\n');
    return '${entry.description}\n\nMedia:\n$links';
  }

  /// RFC 4180: quote fields containing separators, quotes or line breaks.
  static String _escape(String value) {
    if (!value.contains(RegExp(r'[",\r\n]'))) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}
