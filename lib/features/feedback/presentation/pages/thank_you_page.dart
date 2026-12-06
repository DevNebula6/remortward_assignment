import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/pad_colors.dart';
import '../../../../core/widgets/report_sheet.dart';
import '../bloc/feedback_flow_bloc.dart';

/// The pink reporter's copy left after the sheet is torn off. Returns to a
/// fresh User Details sheet on its own.
class ThankYouPage extends StatefulWidget {
  const ThankYouPage({
    super.key,
    required this.userName,
    required this.reportNumber,
    this.summary = '',
  });

  static const redirectAfter = Duration(seconds: 4);

  final String userName;
  final int? reportNumber;

  /// The issue summary, shown as the carbon impression on the copy.
  final String summary;

  static Route<void> route({
    required String userName,
    required int? reportNumber,
    String summary = '',
    required bool reducedMotion,
  }) {
    return PageRouteBuilder<void>(
      transitionDuration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 350),
      reverseTransitionDuration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => ThankYouPage(
        userName: userName,
        reportNumber: reportNumber,
        summary: summary,
      ),
      transitionsBuilder: (_, animation, _, child) {
        final curve = CurvedAnimation(
          parent: animation,
          curve: AppMotion.enter,
        );
        return FadeTransition(
          opacity: curve,
          child: ScaleTransition(
            scale: Tween(begin: 0.94, end: 1.0).animate(curve),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<ThankYouPage> createState() => _ThankYouPageState();
}

class _ThankYouPageState extends State<ThankYouPage>
    with SingleTickerProviderStateMixin {
  late final _countdown = AnimationController(
    vsync: this,
    duration: ThankYouPage.redirectAfter,
    // A real 4s even when system animations are off: this is a timer, not
    // decoration.
    animationBehavior: AnimationBehavior.preserve,
  );
  late final DateTime _filedAt = DateTime.now();
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _countdown
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _nextSheet();
      })
      ..forward();
  }

  @override
  void dispose() {
    _countdown.dispose();
    super.dispose();
  }

  void _nextSheet() {
    if (_leaving || !mounted) return;
    _leaving = true;
    _countdown.stop();
    // Clear the draft first so the blank sheet lands as this copy fades.
    context.read<FeedbackFlowBloc>().add(const FeedbackFlowReset());
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = PadColors.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _nextSheet();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: _ReporterCopy(
                        name: widget.userName.trim().split(' ').first,
                        reportNumber: widget.reportNumber,
                        summary: widget.summary,
                        filedAt: _filedAt,
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _countdown,
                  builder: (context, _) {
                    final total = ThankYouPage.redirectAfter.inSeconds;
                    final left = (total * (1 - _countdown.value)).ceil();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'A new form opens in $left s',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(AppTheme.radius),
                          ),
                          child: LinearProgressIndicator(
                            value: 1 - _countdown.value,
                            minHeight: 4,
                            color: pad.ink,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _nextSheet,
                  child: const Text('Start the next report now'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReporterCopy extends StatelessWidget {
  const _ReporterCopy({
    required this.name,
    required this.reportNumber,
    required this.filedAt,
    required this.summary,
  });

  final String name;
  final int? reportNumber;
  final DateTime filedAt;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = PadColors.of(context);
    final onCopy = pad.onCopy;
    final muted = onCopy.withValues(alpha: 0.78);
    String two(int v) => v.toString().padLeft(2, '0');
    final number = reportNumber == null
        ? '—'
        : reportNumber!.toString().padLeft(4, '0');

    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pad.copyPink,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppTheme.radius),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.12),
              offset: const Offset(0, 2),
              blurRadius: 6,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Perforation(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.task_alt, size: 40, color: pad.ink),
                  const SizedBox(height: 20),
                  Text(
                    name.isEmpty ? 'Thank you.' : 'Thank you, $name.',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: onCopy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your report is filed and saved on this device.',
                    style: theme.textTheme.bodyLarge?.copyWith(color: muted),
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    // What they wrote, transferred through the carbon.
                    Semantics(
                      label: 'Issue: $summary',
                      excludeSemantics: true,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: 0.35,
                          sigmaY: 0.35,
                        ),
                        child: Text(
                          summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: pad.ink.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Divider(height: 1, color: onCopy.withValues(alpha: 0.25)),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _Stamp(
                          label: 'Report no.',
                          value: number,
                          color: onCopy,
                          valueColor: pad.ink,
                        ),
                      ),
                      _Stamp(
                        label: 'Filed at',
                        value: '${two(filedAt.hour)}:${two(filedAt.minute)}',
                        color: onCopy,
                        valueColor: onCopy,
                        alignEnd: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Reporter's copy",
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({
    required this.label,
    required this.value,
    required this.color,
    required this.valueColor,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final Color color;
  final Color valueColor;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: color.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
