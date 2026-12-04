import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'backend_test_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final String name;
  final String role;

  const WelcomeScreen({super.key, required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    final isDriver = role == 'driver';

    return Scaffold(
      appBar: AppBar(
        title: Text(isDriver ? 'Driver Dashboard' : 'Passenger Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().logout(),
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isDriver ? Icons.directions_car : Icons.person_outline,
                  size: 90,
                  color: const Color(0xFFE31837),
                ),

                const SizedBox(height: 20),

                Text(
                  'Welcome, $name!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text('Account type: $role'),

                const SizedBox(height: 12),

                const Text('Profile successfully loaded'),

                const SizedBox(height: 24),

                OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BackendTestScreen(),
                    ),
                  ),
                  child: const Text('View available locations'),
                ),

                const SizedBox(height: 12),

                FilledButton(
                  onPressed: () => AuthService().logout(),
                  child: const Text('Log out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
