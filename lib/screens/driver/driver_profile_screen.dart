import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/auth_service.dart';
import '../../services/driver_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/profile_avatar.dart';
import '../shared/profile_photo_screen.dart';
import '../shared/about_screen.dart';
import '../auth/forgot_password_screen.dart';
import 'driver_trip_profile_screen.dart';

class DriverProfileScreen extends StatefulWidget {
  final String name;
  final bool online, fromCache;
  final VoidCallback onSettings;
  const DriverProfileScreen({
    super.key,
    required this.name,
    required this.online,
    required this.fromCache,
    required this.onSettings,
  });

  @override
  State<DriverProfileScreen> createState() => _DriverProfileScreenState();
}

class _DriverProfileScreenState extends State<DriverProfileScreen> {
  final _driver = DriverService();
  late final TextEditingController _name;
  final _form = GlobalKey<FormState>();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name);
  }

  @override
  void didUpdateWidget(covariant DriverProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.name != oldWidget.name && _name.text == oldWidget.name) {
      _name.text = widget.name;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _busy) {
      return;
    }
    final name = _name.text.trim();
    setState(() => _busy = true);
    try {
      await _driver.updateName(name);
      if (mounted) {
        _name.text = name;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Profile saved.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save profile. Check your connection.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _logout() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      // For sequential classroom testing, logout does not change availability.
      // The driver can explicitly go offline on Home.
      await AuthService().logout();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not log out. Reconnect and retry.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Center(child: ProfileAvatar()),
      TextButton.icon(
        onPressed: _busy
            ? null
            : () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePhotoScreen()),
              ),
        icon: const Icon(Icons.camera_alt_outlined),
        label: const Text('Change photo'),
      ),
      const SizedBox(height: 14),
      Text(
        widget.name,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
      ),
      Text(
        FirebaseAuth.instance.currentUser?.email ?? '',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 6),
      const Text('Driver account', textAlign: TextAlign.center),
      const SizedBox(height: 24),
      Text('Edit profile', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              enabled: !_busy,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Display name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty ||
                    value.trim().length > 80) {
                  return 'Enter a name between 1 and 80 characters.';
                }
                return null;
              },
            ),
            FilledButton(
              onPressed: _busy || widget.fromCache ? null : _save,
              child: const Text('Save profile'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Card(
        child: ListTile(
          leading: const Icon(
            Icons.directions_car_outlined,
            color: yangoOrange,
          ),
          title: const Text('Driver & vehicle details'),
          subtitle: const Text('Manage your shared trip card'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DriverTripProfileScreen(),
                  ),
                ),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          leading: const Icon(Icons.settings_outlined, color: yangoOrange),
          title: const Text('Driver settings'),
          subtitle: const Text('Map, earnings and request display'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : widget.onSettings,
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('Availability'),
          subtitle: Text(widget.online ? 'Marked available' : 'Offline'),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About Yango'),
          subtitle: const Text('Version, privacy and terms'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                ),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _busy
            ? null
            : () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
              ),
        child: const Text('Reset password'),
      ),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: _busy ? null : _logout,
        icon: const Icon(Icons.logout),
        label: const Text('Log out'),
      ),
      if (_busy)
        const Padding(
          padding: EdgeInsets.all(8),
          child: LinearProgressIndicator(),
        ),
      const SizedBox(height: 8),
      const Text(
        'Signing out preserves your availability setting and active trip. Switch offline on Home to stop appearing in the availability preview.',
      ),
    ],
  );
}
