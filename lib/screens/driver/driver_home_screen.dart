import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/ride_model.dart';
import '../../services/driver_preferences.dart';
import '../../services/driver_service.dart';
import '../../services/ride_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/yango_ui.dart';
import 'driver_earnings_screen.dart';
import '../shared/trip_updates_screen.dart';
import 'driver_profile_screen.dart';
import 'driver_requests_screen.dart';
import 'driver_settings_screen.dart';
import 'driver_trips_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  final String name;
  const DriverHomeScreen({super.key, required this.name});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  final _driver = DriverService();
  late final Stream<List<RideModel>> _available, _mine;
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _profile;
  late DriverPreferences _preferences;
  bool _availabilityBusy = false;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    final rides = RideService();
    _available = rides.availableRides();
    _mine = rides.driverRides();
    _profile = _driver.watchProfile();
    _preferences = DriverPreferences(uid: _driver.uid);
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await DriverPreferences.load(_driver.uid);
      if (mounted) {
        setState(() => _preferences = preferences);
      }
    } catch (_) {
      if (mounted) {
        _message('Could not load your saved display settings.');
      }
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _setAvailability(bool value) async {
    if (_availabilityBusy) {
      return;
    }
    setState(() => _availabilityBusy = true);
    try {
      await _driver.setOnline(value);
      if (mounted) {
        _message(
          value
              ? 'Availability enabled for simulated requests'
              : 'You are offline',
        );
      }
    } catch (_) {
      if (mounted) {
        _message('Could not update availability. Check your connection.');
      }
    } finally {
      if (mounted) {
        setState(() => _availabilityBusy = false);
      }
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriverSettingsScreen(preferences: _preferences),
      ),
    );
    if (mounted) {
      await _loadPreferences();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const YangoWordmark(pro: true),
      actions: [
        const Icon(Icons.location_on_outlined, color: yangoOrange, size: 19),
        const Text('Lahore'),
        IconButton(
          tooltip: 'Ride updates',
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TripUpdatesScreen(driver: true),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Account',
          icon: const Icon(Icons.person_outline),
          onPressed: () => setState(() => _tab = 3),
        ),
      ],
    ),
    body: SafeArea(
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _profile,
        builder: (context, profileSnapshot) {
          if (profileSnapshot.hasError) {
            return const Center(child: Text('Could not load driver profile.'));
          }
          if (!profileSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = profileSnapshot.data!;
          final data = profile.data();
          if (data == null) {
            return const Center(child: Text('Driver profile not found.'));
          }
          final name = data['name'] as String? ?? widget.name;
          final online = data['driverOnline'] == true;
          if (_tab == 3) {
            return DriverProfileScreen(
              name: name,
              online: online,
              fromCache: profile.metadata.isFromCache,
              onSettings: _openSettings,
            );
          }
          return StreamBuilder<List<RideModel>>(
            stream: _mine,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Unable to check assigned rides. Reconnect and retry.',
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final rides = snapshot.data!;
              if (_tab == 1) {
                return DriverTripsScreen(rides: rides);
              }
              if (_tab == 2) {
                return DriverEarningsScreen(rides: rides);
              }
              return DriverRequestsScreen(
                name: name,
                online: online,
                availabilityBusy: _availabilityBusy,
                profileFromCache: profile.metadata.isFromCache,
                onAvailabilityChanged: _setAvailability,
                rides: rides,
                available: _available,
                preferences: _preferences,
              );
            },
          );
        },
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (index) => setState(() => _tab = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.directions_car_outlined),
          label: 'Trips',
        ),
        NavigationDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          label: 'Earnings',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Account',
        ),
      ],
    ),
  );
}
