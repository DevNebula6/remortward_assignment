import 'dart:async';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// In-memory auth for running the app before Firebase is configured.
/// Enabled with `--dart-define=USE_FAKE_AUTH=true`.
class FakeAuthRepository implements AuthRepository {
  static const _demoUser = AppUser(
    uid: 'demo-owner',
    email: 'owner@example.com',
    displayName: 'Demo Owner',
  );

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _current;

  @override
  Stream<AppUser?> get authStateChanges async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _current = _demoUser;
    _controller.add(_current);
    return _demoUser;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }
}
