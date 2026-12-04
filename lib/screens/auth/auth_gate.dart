import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_selection_screen.dart';
import 'role_selection_screen.dart';
import '../passenger/passenger_home_screen.dart';
import '../driver/driver_home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  Widget _loading() =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
  Widget _error(String message) => Scaffold(
    appBar: AppBar(title: const Text('Yango')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              child: const Text('Return to login'),
            ),
          ],
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, authSnapshot) {
      if (authSnapshot.hasError) return _error('Unable to check login status.');
      if (authSnapshot.connectionState == ConnectionState.waiting) {
        return _loading();
      }
      final user = authSnapshot.data;
      if (user == null) return const LoginSelectionScreen();
      return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        key: ValueKey(user.uid),
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return _error('Unable to load your profile.');
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _loading();
          }
          final data = snapshot.data?.data();
          if (data == null) return const RoleSelectionScreen();
          final name = data['name'] as String? ?? 'User';
          if (data['role'] == 'driver') return DriverHomeScreen(name: name);
          return PassengerHomeScreen(name: name);
        },
      );
    },
  );
}
