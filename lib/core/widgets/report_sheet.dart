import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/pad_colors.dart';

/// A screen laid out as the top sheet of a report pad: an optional strip on
/// the desk, then the paper sheet with its perforation band, a masthead, the
/// scrolling body and a pinned footer, and the carbon copies peeking beneath.
///
/// Every step registers on this same frame so nothing shifts between sheets.
class ReportScreen extends StatelessWidget {
  const ReportScreen({
    super.key,
    this.deskBar,
    required this.masthead,
    required this.title,
    this.subtitle,
    required this.children,
    this.footer,
    this.sheetBuilder,
  });

  /// Controls that sit on the desk above the sheet (back, owner actions).
  final Widget? deskBar;

  /// Right side of the sheet's masthead row (usually the step meter).
  final Widget masthead;

  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// Pinned to the foot of the sheet, above the keyboard.
  final Widget? footer;

  /// Wraps the sheet alone (not the copies), e.g. to tear it off the pad.
  final Widget Function(BuildContext context, Widget sheet)? sheetBuilder;

  static const _gutter = 20.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = PadColors.of(context);

    final sheet = DecoratedBox(
      decoration: BoxDecoration(
        color: pad.paper,
        borderRadius: const BorderRadius.all(Radius.circular(AppTheme.radius)),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.10),
            offset: const Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Perforation(),
          Padding(
            padding: const EdgeInsets.fromLTRB(_gutter, 4, _gutter, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Feedback report',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                masthead,
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _gutter),
            child: Divider(height: 24, thickness: 1, color: pad.ruleSoft),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 24),
              children: [
                Text(
                  title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 8),
                  Text(subtitle!, style: theme.textTheme.bodyMedium),
                ],
                const SizedBox(height: 28),
                ...children,
              ],
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(_gutter, 8, _gutter, _gutter),
              child: footer,
            ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: deskBar ?? const SizedBox.shrink(),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: PadStack(
                  sheet: sheetBuilder?.call(context, sheet) ?? sheet,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sheet with the yellow and pink copies showing under its bottom edge.
class PadStack extends StatelessWidget {
  const PadStack({super.key, required this.sheet});

  final Widget sheet;

  static const copyReveal = 6.0;

  @override
  Widget build(BuildContext context) {
    final pad = PadColors.of(context);
    Widget copy(Color color, double inset, double bottom) => Positioned(
      left: inset,
      right: inset,
      bottom: bottom,
      height: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppTheme.radius),
          ),
        ),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        copy(pad.copyPink, 8, 0),
        copy(pad.copyYellow, 4, copyReveal),
        // The next blank sheet, uncovered when the top one is torn off.
        Padding(
          padding: const EdgeInsets.only(bottom: copyReveal * 2),
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: pad.paper,
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppTheme.radius),
                ),
              ),
              child: const Align(
                alignment: Alignment.topCenter,
                child: Perforation(),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: copyReveal * 2),
          child: sheet,
        ),
      ],
    );
  }
}

/// The dotted tear line across the top of a sheet.
class Perforation extends StatelessWidget {
  const Perforation({super.key, this.height = 20});

  final double height;

  @override
  Widget build(BuildContext context) {
    final pad = PadColors.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: CustomPaint(
          painter: _PerforationPainter(dot: pad.ruleSoft, desk: pad.desk),
        ),
      ),
    );
  }
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter({required this.dot, required this.desk});

  final Color dot;
  final Color desk;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final holes = Paint()..color = dot;
    const spacing = 9.0;
    for (var x = spacing; x < size.width - spacing / 2; x += spacing) {
      canvas.drawCircle(Offset(x, y), 1.6, holes);
    }
    // Notches at both ends, where the sheet was punched for the binding.
    final notch = Paint()..color = desk;
    canvas
      ..drawCircle(Offset(0, y), 5, notch)
      ..drawCircle(Offset(size.width, y), 5, notch);
  }

  @override
  bool shouldRepaint(_PerforationPainter old) =>
      old.dot != dot || old.desk != desk;
}
