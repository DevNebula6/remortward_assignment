import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remortward_assignment/core/error/app_exception.dart';
import 'package:remortward_assignment/core/services/device_info_service.dart';
import 'package:remortward_assignment/features/feedback/data/services/media_picker_service.dart';
import 'package:remortward_assignment/features/feedback/domain/entities/feedback_entry.dart';
import 'package:remortward_assignment/features/feedback/domain/entities/feedback_media.dart';
import 'package:remortward_assignment/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:remortward_assignment/features/feedback/presentation/bloc/feedback_flow_bloc.dart';

class _FakeRepository implements FeedbackRepository {
  FeedbackSubmission? submitted;
  Object? error;

  @override
  Future<int> submit(FeedbackSubmission submission) async {
    if (error != null) throw error!;
    submitted = submission;
    return 7;
  }

  @override
  Future<List<FeedbackEntry>> getAll() async => [];

  @override
  Future<int> count() async => 0;
}

class _FakePicker extends MediaPickerService {
  _FakePicker() : super(ImagePicker());

  List<MediaAttachment> galleryResult = [];

  @override
  Future<List<MediaAttachment>> pickFromGallery({int? limit}) async =>
      galleryResult;
}

class _FakeDeviceInfo extends DeviceInfoService {
  _FakeDeviceInfo() : super(DeviceInfoPlugin());

  @override
  Future<String> describe() async => 'Test Phone · Android 15';
}

const _photo = MediaAttachment(path: '/tmp/a.jpg', type: MediaType.image);

void main() {
  late _FakeRepository repository;
  late _FakePicker picker;
  late FeedbackFlowBloc bloc;

  setUp(() {
    repository = _FakeRepository();
    picker = _FakePicker();
    bloc = FeedbackFlowBloc(
      repository: repository,
      mediaPicker: picker,
      deviceInfo: _FakeDeviceInfo(),
    );
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> fillDraft() async {
    bloc
      ..add(
        const UserDetailsSubmitted(
          name: ' Asha ',
          email: 'asha@example.com',
          contact: '9876543210',
        ),
      )
      ..add(
        const BugDescriptionUpdated(
          title: 'Upload fails',
          description: 'The app crashes when uploading.',
          userDevice: 'Pixel 7',
        ),
      );
    await settle();
  }

  test('started event pre-fills the device description', () async {
    bloc.add(const FeedbackFlowStarted());
    await settle();

    expect(bloc.state.userDevice, 'Test Phone · Android 15');
    expect(bloc.state.detectedDevice, 'Test Phone · Android 15');
  });

  test('submits the collected draft with trimmed values', () async {
    await fillDraft();
    picker.galleryResult = [_photo];
    bloc.add(const MediaPickRequested(MediaPickSource.gallery));
    await settle();

    bloc.add(
      const FeedbackSubmitted(ownerName: 'Owner', ownerEmail: 'o@example.com'),
    );
    await settle();

    expect(bloc.state.status, SubmissionStatus.success);
    final submitted = repository.submitted!;
    expect(submitted.user.name, 'Asha');
    expect(submitted.title, 'Upload fails');
    expect(submitted.userDevice, 'Pixel 7');
    expect(submitted.attachments, [_photo]);
    expect(submitted.ownerEmail, 'o@example.com');
  });

  test('removing an attachment drops it from the draft', () async {
    picker.galleryResult = [_photo];
    bloc.add(const MediaPickRequested(MediaPickSource.gallery));
    await settle();
    bloc.add(const MediaRemoved(_photo));
    await settle();

    expect(bloc.state.attachments, isEmpty);
  });

  test('surfaces repository errors as a failure', () async {
    await fillDraft();
    repository.error = const AppException('Disk full');

    bloc.add(const FeedbackSubmitted(ownerName: null, ownerEmail: 'o@x.com'));
    await settle();

    expect(bloc.state.status, SubmissionStatus.failure);
    expect(bloc.state.errorMessage, 'Disk full');
  });

  test('reset clears the draft but keeps the detected device', () async {
    bloc.add(const FeedbackFlowStarted());
    await fillDraft();

    bloc.add(const FeedbackFlowReset());
    await settle();

    expect(bloc.state.user, isNull);
    expect(bloc.state.title, isEmpty);
    expect(bloc.state.userDevice, 'Test Phone · Android 15');
  });
}
