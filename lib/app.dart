import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/feedback/presentation/bloc/feedback_flow_bloc.dart';
import 'features/feedback/presentation/pages/user_details_page.dart';

class FeedbackApp extends StatelessWidget {
  const FeedbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(const AuthSubscriptionRequested()),
        ),
        // Above MaterialApp so every screen of the flow shares the draft.
        BlocProvider(
          create: (_) =>
              sl<FeedbackFlowBloc>()..add(const FeedbackFlowStarted()),
        ),
      ],
      child: MaterialApp(
        title: 'Feedback Collector',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const _AuthGate(),
      ),
    );
  }
}

/// Picks the root screen from the auth state, and drops any pushed screens
/// and the current draft when the owner signs out.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == AuthStatus.unauthenticated) {
          Navigator.of(context).popUntil((route) => route.isFirst);
          context.read<FeedbackFlowBloc>().add(const FeedbackFlowReset());
        }
      },
      buildWhen: (prev, curr) => prev.status != curr.status,
      builder: (context, state) => switch (state.status) {
        AuthStatus.unknown => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        AuthStatus.unauthenticated => const LoginPage(),
        AuthStatus.authenticated => const UserDetailsPage(),
      },
    );
  }
}
