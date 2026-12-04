import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/passenger_preferences.dart';
import '../../services/ride_service.dart';

class PassengerSettingsScreen extends StatefulWidget {
  const PassengerSettingsScreen({super.key});
  @override
  State<PassengerSettingsScreen> createState() =>
      _PassengerSettingsScreenState();
}

class _PassengerSettingsScreenState extends State<PassengerSettingsScreen> {
  PassengerPreferences? _prefs;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await PassengerPreferences.load(
        FirebaseAuth.instance.currentUser!.uid,
      );
      if (mounted) {
        setState(() {
          _prefs = prefs;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load settings.');
    }
  }

  Future<void> _change({bool? map, bool? saved, String? vehicle}) async {
    final old = _prefs;
    if (_busy || old == null) return;
    final updated = PassengerPreferences(
      uid: old.uid,
      showMap: map ?? old.showMap,
      showSavedPlaces: saved ?? old.showSavedPlaces,
      defaultVehicle: vehicle ?? old.defaultVehicle,
    );
    setState(() => _busy = true);
    try {
      await updated.save();
      if (mounted) setState(() => _prefs = updated);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save settings.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    return Scaffold(
      appBar: AppBar(title: const Text('Passenger settings')),
      body: SafeArea(
        child: _error != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              )
            : prefs == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Preferences are saved for this account on this device.',
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: SwitchListTile(
                      value: prefs.showMap,
                      onChanged: _busy ? null : (v) => _change(map: v),
                      secondary: const Icon(Icons.map_outlined),
                      title: const Text('Show booking map'),
                      subtitle: const Text(
                        'Applies to the initial booking screen',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: SwitchListTile(
                      value: prefs.showSavedPlaces,
                      onChanged: _busy ? null : (v) => _change(saved: v),
                      secondary: const Icon(Icons.star_outline),
                      title: const Text('Show saved-place shortcuts'),
                      subtitle: const Text(
                        'Favorites are always available from Account',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Default vehicle'),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: prefs.defaultVehicle,
                            items: RideService.vehicles
                                .map(
                                  (v) => DropdownMenuItem(
                                    value: v,
                                    child: Text(v),
                                  ),
                                )
                                .toList(),
                            onChanged: _busy
                                ? null
                                : (v) {
                                    if (v != null) _change(vehicle: v);
                                  },
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_busy) const LinearProgressIndicator(),
                ],
              ),
      ),
    );
  }
}
