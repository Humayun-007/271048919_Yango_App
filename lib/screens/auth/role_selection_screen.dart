import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  final _name = TextEditingController();
  final _auth = AuthService();

  String _role = 'passenger';
  bool _loading = false;

  Future<void> _save() async {
    final name = _name.text.trim();

    if (name.isEmpty || name.length > 80) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid name')));
      return;
    }

    setState(() => _loading = true);

    try {
      await _auth.saveProfile(name, _role);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AuthService.errorMessage(error))));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete your profile'),
        actions: [
          IconButton(
            onPressed: _loading ? null : () => _auth.logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'How will you use Yango?',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 24),

              TextField(
                controller: _name,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                color: _role == 'passenger' ? Colors.red.shade50 : null,
                child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Passenger'),
                  subtitle: const Text('Book and manage rides'),
                  trailing: Icon(
                    _role == 'passenger'
                        ? Icons.check_circle
                        : Icons.circle_outlined,
                  ),
                  onTap: _loading
                      ? null
                      : () => setState(() => _role = 'passenger'),
                ),
              ),

              Card(
                color: _role == 'driver' ? Colors.red.shade50 : null,
                child: ListTile(
                  leading: const Icon(Icons.directions_car),
                  title: const Text('Driver'),
                  subtitle: const Text('Accept ride requests'),
                  trailing: Icon(
                    _role == 'driver'
                        ? Icons.check_circle
                        : Icons.circle_outlined,
                  ),
                  onTap: _loading
                      ? null
                      : () => setState(() => _role = 'driver'),
                ),
              ),

              const SizedBox(height: 24),

              FilledButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
