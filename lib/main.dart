import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'firebase_options.dart';
import 'config/supabase_config.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/shared/splash_screen.dart';
import 'services/session_preferences.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const YangoApp());
}

class YangoApp extends StatelessWidget {
  const YangoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Yango',
    debugShowCheckedModeBanner: false,
    theme: yangoTheme(),
    home: const _Startup(),
  );
}

class _Startup extends StatefulWidget {
  const _Startup();
  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  late Future<void> _ready;
  bool _supabaseReady = false;

  @override
  void initState() {
    super.initState();
    _ready = _initialize();
  }

  Future<void> _initialize() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    if (!_supabaseReady) {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      );
      _supabaseReady = true;
    }
    await SessionPreferences.restore();
    // Give the branded launch screen a brief, visible transition.
    await Future<void>.delayed(const Duration(milliseconds: 650));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const SplashScreen();
      }
      if (snapshot.hasError) {
        return SplashScreen(
          failed: true,
          onRetry: () {
            setState(() => _ready = _initialize());
          },
        );
      }
      return const AuthGate();
    },
  );
}
