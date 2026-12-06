import 'package:flutter/material.dart';

/// Placeholder theme; the final visual design replaces this.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    colorSchemeSeed: Colors.indigo,
    useMaterial3: true,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
