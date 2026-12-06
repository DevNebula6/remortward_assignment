import 'dart:async';

import 'package:flutter/material.dart';

/// Shown after a successful submission; returns to User Details on its own.
class ThankYouPage extends StatefulWidget {
  const ThankYouPage({super.key, required this.userName});

  static const redirectAfter = Duration(seconds: 4);

  final String userName;

  @override
  State<ThankYouPage> createState() => _ThankYouPageState();
}

class _ThankYouPageState extends State<ThankYouPage> {
  late int _secondsLeft = ThankYouPage.redirectAfter.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 1) {
        _backToStart();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _backToStart() {
    _timer?.cancel();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = widget.userName.split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 96,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                name.isEmpty ? 'Thank you!' : 'Thank you, $name!',
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Your feedback has been recorded.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Text(
                'Starting a new entry in $_secondsLeft s',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _backToStart,
                child: const Text('Start now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
