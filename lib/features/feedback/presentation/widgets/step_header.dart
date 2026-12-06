import 'package:flutter/material.dart';

/// "Step x of 3" header shared by the feedback flow screens.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
  });

  static const totalSteps = 3;

  final int step;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(value: step / totalSteps),
        const SizedBox(height: 12),
        Text('Step $step of $totalSteps', style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(subtitle, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
