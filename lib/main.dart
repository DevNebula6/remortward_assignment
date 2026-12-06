import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';

/// Run with `--dart-define=USE_FAKE_AUTH=true` to skip Firebase locally.
const _useFakeAuth = bool.fromEnvironment('USE_FAKE_AUTH');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!_useFakeAuth) await Firebase.initializeApp();
  configureDependencies(useFakeAuth: _useFakeAuth);
  runApp(const FeedbackApp());
}
