import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/profile_service.dart';
import '../../widgets/profile_avatar.dart';
import '../auth/forgot_password_screen.dart';
import 'profile_photo_screen.dart';

class PassengerProfileScreen extends StatefulWidget {
  final String name;
  const PassengerProfileScreen({super.key, required this.name});
  @override
  State<PassengerProfileScreen> createState() => _PassengerProfileScreenState();
}

class _PassengerProfileScreenState extends State<PassengerProfileScreen> {
  final _service = ProfileService();
  late final TextEditingController _name;
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await _service
          .updateName(_name.text)
          .timeout(const Duration(seconds: 20));
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Profile saved.')));
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Save not confirmed. Check your connection.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit profile')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: ProfileAvatar(radius: 50)),
          TextButton.icon(
            onPressed: _busy
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfilePhotoScreen(),
                    ),
                  ),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Change photo'),
          ),
          Text(
            FirebaseAuth.instance.currentUser?.email ?? '',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Form(
            key: _form,
            child: TextFormField(
              controller: _name,
              maxLength: 80,
              enabled: !_busy,
              decoration: const InputDecoration(
                labelText: 'Display name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty || v.trim().length > 80
                  ? 'Enter a name between 1 and 80 characters.'
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: const Text('Save profile'),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _busy
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForgotPasswordScreen(),
                    ),
                  ),
            child: const Text('Reset password'),
          ),
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    ),
  );
}
