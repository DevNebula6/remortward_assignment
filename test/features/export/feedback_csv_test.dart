import 'package:flutter_test/flutter_test.dart';
import 'package:remortward_assignment/features/export/data/feedback_csv.dart';
import 'package:remortward_assignment/features/feedback/domain/entities/feedback_entry.dart';
import 'package:remortward_assignment/features/feedback/domain/entities/feedback_media.dart';
import 'package:remortward_assignment/features/feedback/domain/entities/feedback_user.dart';

FeedbackEntry _entry({
  String description = 'Crash on upload',
  List<FeedbackMedia> media = const [],
  String? ownerName = 'Owner',
}) {
  final time = DateTime(2026, 12, 6, 10);
  return FeedbackEntry(
    id: 1,
    ownerName: ownerName,
    ownerEmail: 'owner@example.com',
    user: FeedbackUser(
      id: 1,
      name: 'Asha',
      email: 'asha@example.com',
      contact: '+91 9876543210',
      createdAt: time,
    ),
    title: 'Upload fails',
    description: description,
    userDevice: 'Google Pixel 7 · Android 14',
    media: media,
    createdAt: time,
  );
}

List<String> _lines(String csv) => csv.substring(1).split('\r\n');

void main() {
  test('starts with a BOM and the required header row', () {
    final csv = FeedbackCsv.build([]);

    expect(csv.startsWith('﻿'), isTrue);
    expect(
      _lines(csv).first,
      'Device Owner,User Details,Bug/Issue,User Device,'
      'Description and Media Links',
    );
  });

  test('writes one quoted row per entry with media links', () {
    final csv = FeedbackCsv.build([
      _entry(
        media: const [
          FeedbackMedia(
            type: MediaType.image,
            fileName: 'a.jpg',
            uri: 'content://media/1',
            displayPath: 'Download/FeedbackCollector/Media/a.jpg',
          ),
        ],
      ),
    ]);

    expect(
      csv,
      contains(
        'Owner (owner@example.com),'
        '"Name: Asha\nEmail: asha@example.com\nContact: +91 9876543210",'
        'Upload fails,'
        'Google Pixel 7 · Android 14,'
        '"Crash on upload\n\nMedia:\nDownload/FeedbackCollector/Media/a.jpg"',
      ),
    );
  });

  test('escapes quotes and commas', () {
    final csv = FeedbackCsv.build([
      _entry(description: 'Said "hi", then crashed'),
    ]);

    expect(csv, contains('"Said ""hi"", then crashed"'));
  });

  test('falls back to the owner email when there is no name', () {
    final csv = FeedbackCsv.build([_entry(ownerName: null)]);

    expect(_lines(csv)[1], startsWith('owner@example.com,'));
  });
}
