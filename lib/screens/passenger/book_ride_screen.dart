import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/passenger_preferences.dart';
import '../../models/location_model.dart';
import '../../services/supabase_service.dart';
import '../../widgets/map_widget.dart';
import '../../widgets/yango_ui.dart';
import 'select_location_screen.dart';
import '../shared/favorites_screen.dart';
import 'choose_destination_screen.dart';
import 'fare_estimate_screen.dart';

class BookRideScreen extends StatefulWidget {
  final bool embedded;
  final String? name;
  const BookRideScreen({super.key, this.embedded = false, this.name});
  @override
  State<BookRideScreen> createState() => _BookRideScreenState();
}

class _BookRideScreenState extends State<BookRideScreen> {
  late Future<List<LocationModel>> _locations;
  String? _pickup, _destination;
  String _vehicle = 'Economy';
  bool _showMap = true, _showSaved = true, _vehicleTouched = false;
  @override
  void initState() {
    super.initState();
    _locations = SupabaseService().getLocations();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await PassengerPreferences.load(
        FirebaseAuth.instance.currentUser!.uid,
      );
      if (mounted) {
        setState(() {
          _showMap = prefs.showMap;
          _showSaved = prefs.showSavedPlaces;
          if (!_vehicleTouched) _vehicle = prefs.defaultVehicle;
        });
      }
    } catch (_) {
      /* Keep usable defaults if local preferences cannot load. */
    }
  }

  Future<void> _choose(List<LocationModel> locations, bool pickup) async {
    final chosen = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => pickup
            ? SelectLocationScreen(locations: locations, initialPickup: _pickup)
            : ChooseDestinationScreen(
                locations: locations,
                pickup: _pickup,
                initialDestination: _destination,
              ),
      ),
    );
    if (!mounted || chosen == null) return;
    setState(() {
      if (pickup) {
        _pickup = chosen;
        if (_destination == chosen) _destination = null;
      } else {
        _destination = chosen;
      }
    });
  }

  Future<void> _favorite(List<LocationModel> locations, bool pickup) async {
    final chosen = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const FavoritesScreen(pickMode: true)),
    );
    if (!mounted || chosen == null || !locations.any((l) => l.name == chosen)) {
      return;
    }
    setState(() {
      if (pickup) {
        _pickup = chosen;
        if (_destination == chosen) _destination = null;
      } else {
        _destination = chosen;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<LocationModel>>(
      future: _locations,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Unable to load locations. Check your connection.'),
                TextButton(
                  onPressed: () => setState(
                    () => _locations = SupabaseService().getLocations(),
                  ),
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }
        final locations = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_showMap) ...[
              RideMap(pickup: _pickup, destination: _destination, height: 235),
              const SizedBox(height: 16),
            ],
            Text(
              widget.name == null
                  ? 'Where are you going?'
                  : 'Where to, ${widget.name}?',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            PlaceSummary(
              pickup: _pickup,
              destination: _destination,
              onPickup: () => _choose(locations, true),
              onDestination: () => _choose(locations, false),
            ),
            if (_showSaved)
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () => _favorite(locations, true),
                    icon: const Icon(Icons.star_outline),
                    label: const Text('Saved pickup'),
                  ),
                  TextButton.icon(
                    onPressed: () => _favorite(locations, false),
                    icon: const Icon(Icons.star_outline),
                    label: const Text('Saved destination'),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            const Text(
              'Choose your ride',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 10),
            VehicleChoices(
              pickup: _pickup,
              destination: _destination,
              selected: _vehicle,
              onChanged: (value) => setState(() {
                _vehicleTouched = true;
                _vehicle = value;
              }),
            ),
            const SizedBox(height: 10),
            const Text(
              'Estimated fares · simulation only',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed:
                  _pickup == null ||
                      _destination == null ||
                      _pickup == _destination
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FareEstimateScreen(
                          pickup: _pickup!,
                          destination: _destination!,
                          vehicle: _vehicle,
                        ),
                      ),
                    ),
              child: const Text('Review fare'),
            ),
          ],
        );
      },
    );
    return widget.embedded
        ? body
        : Scaffold(
            appBar: AppBar(title: const Text('Book a ride')),
            body: SafeArea(child: body),
          );
  }
}
