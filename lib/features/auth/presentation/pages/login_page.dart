import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/pad_colors.dart';
import '../../../../core/widgets/report_sheet.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          curr.errorMessage != null && prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(flex: 2),
                      const Center(child: _PadObject()),
                      const SizedBox(height: 48),
                      Text(
                        'Feedback Collector',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Collect bug reports from anyone, right on this '
                        'phone. Every report stays on this device until '
                        'you export it.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(flex: 3),
                      const SizedBox(height: 32),
                      const _SignInButton(),
                      const SizedBox(height: 12),
                      Text(
                        'Sign in as the device owner. The first Google '
                        'account used here becomes the only one allowed.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignInButton extends StatelessWidget {
  const _SignInButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (prev, curr) => prev.isSigningIn != curr.isSigningIn,
      builder: (context, state) {
        return FilledButton(
          // Stays inked while signing in; repeat taps are ignored.
          onPressed: () {
            if (!state.isSigningIn) {
              context.read<AuthBloc>().add(const AuthGoogleSignInRequested());
            }
          },
          child: state.isSigningIn
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text('Signing in…'),
                  ],
                )
              : const Text('Sign in with Google'),
        );
      },
    );
  }
}

/// A small report pad: pink and yellow copies fanned under a filled-in sheet.
class _PadObject extends StatelessWidget {
  const _PadObject();

  static const _size = Size(168, 212);

  @override
  Widget build(BuildContext context) {
    final pad = PadColors.of(context);
    final shadow = Theme.of(context).colorScheme.shadow;

    Widget sheet(Color color, double angle, Offset offset, {Widget? child}) {
      return Transform.translate(
        offset: offset,
        child: Transform.rotate(
          angle: angle,
          child: Container(
            width: _size.width,
            height: _size.height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.all(
                Radius.circular(AppTheme.radius),
              ),
              boxShadow: [
                BoxShadow(
                  color: shadow.withValues(alpha: 0.12),
                  offset: const Offset(0, 2),
                  blurRadius: 6,
                ),
              ],
            ),
            child: child,
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: SizedBox(
        width: _size.width + 48,
        height: _size.height + 32,
        child: Stack(
          alignment: Alignment.center,
          children: [
            sheet(pad.copyPink, 6 * math.pi / 180, const Offset(18, 10)),
            sheet(pad.copyYellow, -4 * math.pi / 180, const Offset(-14, 6)),
            sheet(pad.paper, 0, Offset.zero, child: const _MiniForm()),
          ],
        ),
      ),
    );
  }
}

/// The front sheet's printed form, three boxes, two already inked in.
class _MiniForm extends StatelessWidget {
  const _MiniForm();

  @override
  Widget build(BuildContext context) {
    final pad = PadColors.of(context);

    Widget box({double? ink, double height = 30}) => Container(
      height: height,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(6, 5, 6, 0),
      decoration: BoxDecoration(
        border: Border.all(color: pad.rule, width: 0.8),
        borderRadius: const BorderRadius.all(Radius.circular(1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 22, height: 2.5, color: pad.ruleSoft),
          const SizedBox(height: 6),
          if (ink != null)
            FractionallySizedBox(
              widthFactor: ink,
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  color: pad.ink,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Perforation(height: 14),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              box(ink: 0.62),
              box(ink: 0.85),
              box(height: 58),
              const SizedBox(height: 4),
              Container(
                height: 16,
                decoration: BoxDecoration(
                  color: pad.ink,
                  borderRadius: const BorderRadius.all(Radius.circular(1)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
