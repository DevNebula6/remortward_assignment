import 'package:flutter/material.dart';

/// Report-pad surfaces that Material's [ColorScheme] has no role for.
@immutable
class PadColors extends ThemeExtension<PadColors> {
  const PadColors({
    required this.desk,
    required this.paper,
    required this.rule,
    required this.ruleSoft,
    required this.ink,
    required this.inkWash,
    required this.copyYellow,
    required this.copyPink,
    required this.onCopy,
  });

  /// Ground the pad rests on.
  final Color desk;

  /// The report sheet.
  final Color paper;

  /// Field box rules (meets 3:1 against [paper]).
  final Color rule;

  /// Hairlines that only separate, never bound a control.
  final Color ruleSoft;

  /// Carbon ink: entered text, focus, the one primary action.
  final Color ink;

  /// Faint ink tint behind the focused box.
  final Color inkWash;

  /// The yellow and pink carbon copies beneath the sheet.
  final Color copyYellow;
  final Color copyPink;

  /// Text on either copy.
  final Color onCopy;

  static const light = PadColors(
    desk: Color(0xFFE4E7EC),
    paper: Color(0xFFFBFCFD),
    rule: Color(0xFF8A93A3),
    ruleSoft: Color(0xFFCBD1DA),
    ink: Color(0xFF1F3A93),
    inkWash: Color(0xFFEEF1FA),
    copyYellow: Color(0xFFF6D94A),
    copyPink: Color(0xFFF2B8C6),
    onCopy: Color(0xFF23272F),
  );

  static const dark = PadColors(
    desk: Color(0xFF0B0F1A),
    paper: Color(0xFF151B2B),
    rule: Color(0xFF6E7890),
    ruleSoft: Color(0xFF2F3850),
    ink: Color(0xFFA9BEFF),
    inkWash: Color(0xFF1C2645),
    copyYellow: Color(0xFF6B5D1F),
    copyPink: Color(0xFF6E3A4A),
    onCopy: Color(0xFFF1F3F6),
  );

  static PadColors of(BuildContext context) {
    final colors = Theme.of(context).extension<PadColors>();
    assert(colors != null, 'PadColors missing from the theme');
    return colors!;
  }

  @override
  PadColors copyWith({
    Color? desk,
    Color? paper,
    Color? rule,
    Color? ruleSoft,
    Color? ink,
    Color? inkWash,
    Color? copyYellow,
    Color? copyPink,
    Color? onCopy,
  }) {
    return PadColors(
      desk: desk ?? this.desk,
      paper: paper ?? this.paper,
      rule: rule ?? this.rule,
      ruleSoft: ruleSoft ?? this.ruleSoft,
      ink: ink ?? this.ink,
      inkWash: inkWash ?? this.inkWash,
      copyYellow: copyYellow ?? this.copyYellow,
      copyPink: copyPink ?? this.copyPink,
      onCopy: onCopy ?? this.onCopy,
    );
  }

  @override
  PadColors lerp(PadColors? other, double t) {
    if (other == null) return this;
    return PadColors(
      desk: Color.lerp(desk, other.desk, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      ruleSoft: Color.lerp(ruleSoft, other.ruleSoft, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkWash: Color.lerp(inkWash, other.inkWash, t)!,
      copyYellow: Color.lerp(copyYellow, other.copyYellow, t)!,
      copyPink: Color.lerp(copyPink, other.copyPink, t)!,
      onCopy: Color.lerp(onCopy, other.onCopy, t)!,
    );
  }
}
