import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/pad_colors.dart';

/// Three form tick-boxes: inked up to the current sheet.
class StepMeter extends StatelessWidget {
  const StepMeter({super.key, required this.step, this.total = 3});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = PadColors.of(context);
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.medium;

    return Semantics(
      label: 'Step $step of $total',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= total; i++) ...[
            AnimatedContainer(
              duration: duration,
              curve: AppMotion.enter,
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: i <= step ? pad.ink : Colors.transparent,
                border: Border.all(
                  color: i <= step ? pad.ink : pad.rule,
                  width: 1.5,
                ),
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppTheme.radius),
                ),
              ),
              child: i < step
                  ? Icon(
                      Icons.check,
                      size: 11,
                      color: theme.colorScheme.onPrimary,
                    )
                  : null,
            ),
            const SizedBox(width: 4),
          ],
          const SizedBox(width: 4),
          Text(
            '$step of $total',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
