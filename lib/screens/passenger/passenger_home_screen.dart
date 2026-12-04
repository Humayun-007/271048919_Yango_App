import 'package:flutter/material.dart';

import '../../models/ride_model.dart';
import '../../services/ride_service.dart';
import '../../widgets/ride_list.dart';
import '../../widgets/map_widget.dart';
import '../../widgets/yango_ui.dart';
import '../../utils/app_theme.dart';
import '../shared/passenger_account_screen.dart';
import '../shared/trip_updates_screen.dart';
import '../shared/passenger_activity_screen.dart';
import 'book_ride_screen.dart';
import 'ride_tracking_screen.dart';

class PassengerHomeScreen extends StatefulWidget {
  final String name;
  const PassengerHomeScreen({super.key, required this.name});
  @override
  State<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends State<PassengerHomeScreen> {
  late final Stream<List<RideModel>> _rides;
  int _tab = 0;
  @override
  void initState() {
    super.initState();
    _rides = RideService().passengerRides();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const YangoWordmark(),
      actions: [
        const Icon(Icons.location_on_outlined, size: 17, color: yangoOrange),
        const Text('Lahore'),
        IconButton(
          tooltip: 'Ride updates',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TripUpdatesScreen(driver: false),
            ),
          ),
          icon: const Icon(Icons.notifications_outlined),
        ),
        IconButton(
          tooltip: 'Account',
          onPressed: () => setState(() => _tab = 3),
          icon: const Icon(Icons.person_outline),
        ),
      ],
    ),
    body: SafeArea(
      child: StreamBuilder<List<RideModel>>(
        stream: _rides,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Could not check rides. Reopen the app and try again.',
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rides = snapshot.data!;
          final active = rides.where((r) => !r.finished).toList();
          if (_tab == 1) {
            return RideCards(rides: rides, emptyText: 'No rides yet.');
          }
          if (_tab == 2) return PassengerActivityScreen(rides: rides);
          if (_tab == 3) return PassengerAccountScreen(name: widget.name);
          if (active.isEmpty) {
            return BookRideScreen(embedded: true, name: widget.name);
          }
          final current = active.first;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RideMap(
                pickup: current.pickup,
                destination: current.destination,
                height: 240,
              ),
              const SizedBox(height: 16),
              const Text(
                'Your active ride',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text('Simulation mode · trip status only'),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.directions_car_outlined,
                    color: yangoOrange,
                  ),
                  title: Text(current.statusLabel),
                  subtitle: Text('${current.pickup} → ${current.destination}'),
                  trailing: Text('PKR ${current.fare}'),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RideTrackingScreen(rideId: current.id),
                  ),
                ),
                icon: const Icon(Icons.location_on_outlined),
                label: const Text('Track your ride'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Finish or cancel your current ride before booking another.',
              ),
            ],
          );
        },
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (value) => setState(() => _tab = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(
          icon: Icon(Icons.directions_car_outlined),
          label: 'Rides',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Activity',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Account',
        ),
      ],
    ),
  );
}
