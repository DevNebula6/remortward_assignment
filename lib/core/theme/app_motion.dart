import 'package:flutter/widgets.dart';

/// Durations and curves for the app's few deliberate motions.
abstract final class AppMotion {
  /// Focus ink, step-meter fill, small state changes.
  static const fast = Duration(milliseconds: 150);

  /// Errors appearing, tiles arriving.
  static const medium = Duration(milliseconds: 250);

  /// The sheet tearing off the pad on submit.
  static const tear = Duration(milliseconds: 420);

  /// A fresh sheet landing on the pad.
  static const land = Duration(milliseconds: 320);

  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;

  /// True when the user turned animations off in system settings.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
