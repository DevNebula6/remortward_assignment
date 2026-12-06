import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../export/presentation/widgets/export_button.dart';
import '../bloc/feedback_flow_bloc.dart';

/// Desk strip on steps 2 and 3: back, and a way out for the reporter.
class FlowDeskBar extends StatelessWidget {
  const FlowDeskBar({super.key});

  Future<void> _discard(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard this report?'),
        content: const Text(
          'Everything entered so far will be cleared and the form will '
          'start again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final bloc = context.read<FeedbackFlowBloc>();
    // Pop first: leaving a step saves its draft, which the reset then clears.
    Navigator.of(context).popUntil((route) => route.isFirst);
    bloc.add(const FeedbackFlowReset());
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        const Spacer(),
        // An exit, not an action: kept neutral so ink stays on Next/Submit.
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          onPressed: () => _discard(context),
          child: const Text('Discard report'),
        ),
      ],
    );
  }
}

/// Desk strip on step 1: who owns the device, plus owner-only tools.
class OwnerDeskBar extends StatelessWidget {
  const OwnerDeskBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final owner = context.select((AuthBloc bloc) => bloc.state.user);
    final ownerName = owner?.displayName?.trim();

    final bar = Row(
      children: [
        const SizedBox(width: 12),
        Icon(
          Icons.verified_user_outlined,
          size: 18,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            ownerName == null || ownerName.isEmpty
                ? (owner?.email ?? '')
                : ownerName,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const ExportButton(),
        // Guarded by the owner's fingerprint / device credential in AuthBloc.
        IconButton(
          tooltip: 'Sign out (owner only)',
          icon: const Icon(Icons.logout),
          onPressed: () =>
              context.read<AuthBloc>().add(const AuthSignOutRequested()),
        ),
      ],
    );

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          curr.errorMessage != null && prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      child: bar,
    );
  }
}
