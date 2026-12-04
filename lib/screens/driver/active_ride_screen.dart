import 'package:flutter/material.dart';

import '../../utils/user_message.dart';
import '../../models/ride_model.dart';
import '../../services/ride_service.dart';
import '../../widgets/map_widget.dart';
import '../shared/trip_chat_screen.dart';

class ActiveRideScreen extends StatefulWidget {
  final String rideId;
  const ActiveRideScreen({super.key, required this.rideId});
  @override
  State<ActiveRideScreen> createState() => _ActiveRideScreenState();
}

class _ActiveRideScreenState extends State<ActiveRideScreen> {
  final _service = RideService();
  late final Stream<RideModel?> _ride;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _ride = _service.watchRide(widget.rideId);
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userMessage(
                e,
                fallback: 'Unable to update trip. Please try again.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  static const _actions = {
    'accepted': 'On my way',
    'on_the_way': 'Mark arrived',
    'arrived': 'Start trip',
    'started': 'Complete trip',
  };
  static const _headings = {
    'requested': 'New ride request',
    'accepted': 'Prepare for pickup',
    'on_the_way': 'Pick up passenger',
    'arrived': 'Ready to start',
    'started': 'Trip in progress',
    'completed': 'Trip completed',
    'cancelled': 'Trip cancelled',
  };
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Trip management')),
    body: SafeArea(
      child: StreamBuilder<RideModel?>(
        stream: _ride,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Ride unavailable or access changed. Go back.'),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final r = snapshot.data;
          if (r == null) {
            return const Center(child: Text('Ride no longer exists.'));
          }
          final assigned = r.driverId == _service.uid;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _headings[r.status] ?? r.statusLabel,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Text('Simulated trip · driver controls'),
              const SizedBox(height: 16),
              RideMap(pickup: r.pickup, destination: r.destination),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Estimated trip fare'),
                      Text(
                        'PKR ${r.fare}',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      Text(r.vehicle),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.my_location),
                      title: Text(r.pickup),
                      subtitle: const Text('Passenger pickup'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(r.destination),
                      subtitle: const Text('Drop-off'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Current status: ${r.statusLabel}'),
              const SizedBox(height: 16),
              if (assigned && !r.finished)
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TripChatScreen(rideId: r.id),
                    ),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Message passenger'),
                ),
              if (_busy) const Center(child: CircularProgressIndicator()),
              if (!_busy &&
                  r.status == 'requested' &&
                  r.passengerId != _service.uid)
                FilledButton(
                  onPressed: () => _perform(() => _service.acceptRide(r.id)),
                  child: const Text('Accept ride'),
                ),
              if (!_busy && assigned && _actions.containsKey(r.status))
                FilledButton(
                  onPressed: () =>
                      _perform(() => _service.advanceRide(r.id, r.status)),
                  child: Text(_actions[r.status]!),
                ),
              if (r.finished)
                const Text('This trip has ended. Return to your dashboard.'),
            ],
          );
        },
      ),
    ),
  );
}
