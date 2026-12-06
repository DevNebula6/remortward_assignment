import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:remortward_assignment/core/services/biometric_service.dart';
import 'package:remortward_assignment/features/export/domain/repositories/export_repository.dart';
import 'package:remortward_assignment/features/export/presentation/bloc/export_bloc.dart';

class _FakeExportRepository implements ExportRepository {
  int count = 2;
  bool exported = false;

  @override
  Future<int> feedbackCount() async => count;

  @override
  Future<ExportResult> exportCsv() async {
    exported = true;
    return const ExportResult(location: 'Download/x.csv', entryCount: 2);
  }
}

class _FakeBiometric extends BiometricService {
  _FakeBiometric(this.result) : super(LocalAuthentication());

  final bool result;

  @override
  Future<bool> authenticate(String reason) async => result;
}

void main() {
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('exports only after the owner authenticates', () async {
    final repository = _FakeExportRepository();
    final bloc = ExportBloc(
      repository: repository,
      biometric: _FakeBiometric(true),
    );

    bloc.add(const ExportRequested());
    await settle();

    expect(repository.exported, isTrue);
    expect(bloc.state.status, ExportStatus.success);
    expect(bloc.state.message, 'Exported 2 entries to Download/x.csv');
    await bloc.close();
  });

  test('does not export when authentication is cancelled', () async {
    final repository = _FakeExportRepository();
    final bloc = ExportBloc(
      repository: repository,
      biometric: _FakeBiometric(false),
    );

    bloc.add(const ExportRequested());
    await settle();

    expect(repository.exported, isFalse);
    expect(bloc.state.status, ExportStatus.idle);
    await bloc.close();
  });

  test('reports when there is nothing to export', () async {
    final repository = _FakeExportRepository()..count = 0;
    final bloc = ExportBloc(
      repository: repository,
      biometric: _FakeBiometric(true),
    );

    bloc.add(const ExportRequested());
    await settle();

    expect(repository.exported, isFalse);
    expect(bloc.state.status, ExportStatus.failure);
    await bloc.close();
  });
}
