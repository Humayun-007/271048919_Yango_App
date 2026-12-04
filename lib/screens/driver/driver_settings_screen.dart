import 'package:flutter/material.dart';

import '../../services/driver_preferences.dart';

class DriverSettingsScreen extends StatefulWidget {
  final DriverPreferences preferences;
  const DriverSettingsScreen({super.key, required this.preferences});

  @override
  State<DriverSettingsScreen> createState() => _DriverSettingsScreenState();
}

class _DriverSettingsScreenState extends State<DriverSettingsScreen> {
  late DriverPreferences _preferences;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences;
  }

  Future<void> _change(String key, bool value) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await _preferences.set(key, value);
      final refreshed = await DriverPreferences.load(_preferences.uid);
      if (mounted) {
        setState(() => _preferences = refreshed);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to save this setting.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Driver settings')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Dashboard preferences',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Changes are saved automatically on this device for your account.',
          ),
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile(
              value: _preferences.showMap,
              secondary: const Icon(Icons.map_outlined),
              title: const Text('Show dashboard map'),
              subtitle: const Text('Display the interactive map on Home'),
              onChanged: _busy ? null : (value) => _change('showMap', value),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              value: _preferences.showEarnings,
              secondary: const Icon(Icons.account_balance_wallet_outlined),
              title: const Text('Show earnings summary'),
              subtitle: const Text('Display today’s completed fares on Home'),
              onChanged: _busy
                  ? null
                  : (value) => _change('showEarnings', value),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              value: _preferences.newestFirst,
              secondary: const Icon(Icons.sort),
              title: const Text('Newest requests first'),
              subtitle: const Text('Turn off to display oldest requests first'),
              onChanged: _busy
                  ? null
                  : (value) => _change('newestFirst', value),
            ),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(12),
              child: LinearProgressIndicator(),
            ),
          const SizedBox(height: 20),
          const Text(
            'Go to Home to change your online or offline availability.',
          ),
        ],
      ),
    ),
  );
}
