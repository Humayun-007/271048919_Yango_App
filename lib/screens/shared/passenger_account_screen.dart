import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/auth_service.dart';
import '../../widgets/profile_avatar.dart';
import 'favorites_screen.dart';
import 'about_screen.dart';
import 'passenger_profile_screen.dart';
import 'passenger_settings_screen.dart';

class PassengerAccountScreen extends StatelessWidget {
  final String name;
  const PassengerAccountScreen({super.key, required this.name});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Center(child: ProfileAvatar()),
      const SizedBox(height: 12),
      Text(
        name,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      ),
      Text(
        FirebaseAuth.instance.currentUser?.email ?? '',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 24),
      Card(
        child: ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text('Edit profile'),
          subtitle: const Text('Name, photo and password'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PassengerProfileScreen(name: name),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          leading: const Icon(Icons.settings_outlined),
          title: const Text('Settings'),
          subtitle: const Text('Map, favorite shortcuts and default vehicle'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PassengerSettingsScreen()),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          leading: const Icon(Icons.star_outline),
          title: const Text('Favorite places'),
          subtitle: const Text('Save, edit and sync frequently used places'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FavoritesScreen()),
          ),
        ),
      ),
      const SizedBox(height: 20),
      Card(
        child: ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About Yango'),
          subtitle: const Text('Version, privacy and terms'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AboutScreen()),
          ),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: () => AuthService().logout(),
        icon: const Icon(Icons.logout),
        label: const Text('Log out'),
      ),
    ],
  );
}
