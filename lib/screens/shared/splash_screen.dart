import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import '../../widgets/yango_ui.dart';

class SplashScreen extends StatelessWidget {
  final bool failed;
  final VoidCallback? onRetry;
  const SplashScreen({super.key, this.failed = false, this.onRetry});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFFF8F1),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const YangoBrandMark(size: 104),
              const SizedBox(height: 24),
              const Text(
                'yango',
                style: TextStyle(
                  fontSize: 48,
                  color: yangoInk,
                  letterSpacing: -2.5,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your journey, connected.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: yangoInk),
              ),
              const SizedBox(height: 36),
              if (failed) ...[
                const Text(
                  'Unable to start Yango. Check your connection and try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
              ] else ...[
                const SizedBox(
                  width: 112,
                  child: LinearProgressIndicator(minHeight: 3),
                ),
                const SizedBox(height: 16),
                const Text('Getting things ready…'),
              ],
              const SizedBox(height: 24),
              const Text(
                'Independent ride-booking simulation',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
