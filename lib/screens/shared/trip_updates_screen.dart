import 'package:flutter/material.dart';

import '../../models/ride_model.dart';
import '../../services/ride_service.dart';
import '../driver/active_ride_screen.dart';
import '../passenger/ride_tracking_screen.dart';

class TripUpdatesScreen extends StatefulWidget {
  final bool driver;
  const TripUpdatesScreen({super.key, required this.driver});
  @override
  State<TripUpdatesScreen> createState() => _TripUpdatesScreenState();
}

class _TripUpdatesScreenState extends State<TripUpdatesScreen> {
  late final Stream<List<RideModel>> _rides;
  @override
  void initState() {
    super.initState();
    final service = RideService();
    _rides = widget.driver ? service.driverRides() : service.passengerRides();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ride updates')),
    body: SafeArea(
      child: StreamBuilder<List<RideModel>>(
        stream: _rides,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load updates.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rides = [...snapshot.data!]
            ..sort(
              (a, b) => (b.updatedAt ?? DateTime(1970)).compareTo(
                a.updatedAt ?? DateTime(1970),
              ),
            );
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Latest trip updates. This inbox refreshes while open.',
              ),
              const SizedBox(height: 14),
              if (rides.isEmpty)
                const Center(child: Text('No ride updates yet.')),
              for (final r in rides)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.notifications_outlined,
                        color: Colors.orange,
                      ),
                      title: Text(r.statusLabel),
                      subtitle: Text(
                        '${r.pickup} → ${r.destination}${r.updatedAt == null ? '' : '\n${r.updatedAt!.toLocal().toString().split('.').first}'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => widget.driver
                              ? ActiveRideScreen(rideId: r.id)
                              : RideTrackingScreen(rideId: r.id),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
