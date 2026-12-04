import 'package:flutter/material.dart';

import '../../utils/user_message.dart';
import '../../models/ride_model.dart';
import '../../services/ride_service.dart';
import '../../widgets/map_widget.dart';
import '../../widgets/assigned_driver_card.dart';
import '../shared/trip_chat_screen.dart';
import 'rate_driver_screen.dart';

class RideTrackingScreen extends StatefulWidget {
  final String rideId;
  const RideTrackingScreen({super.key, required this.rideId});
  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends State<RideTrackingScreen> {
  final _service = RideService();
  late final Stream<RideModel?> _ride;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _ride = _service.watchRide(widget.rideId);
  }

  Future<void> _perform(
    Future<void> Function() action, {
    bool close = false,
  }) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) {
        return;
      }
      if (close) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userMessage(
              e,
              fallback: 'Unable to update ride. Please try again.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _confirm(
    String message,
    Future<void> Function() action, {
    bool close = false,
  }) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Go back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      await _perform(action, close: close);
    }
  }

  static const _steps = [
    'requested',
    'accepted',
    'on_the_way',
    'arrived',
    'started',
    'completed',
  ];
  static const _labels = [
    'Searching for driver',
    'Accepted',
    'On the way',
    'Arrived',
    'Started',
    'Completed',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your ride')),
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
          final passenger = r.passengerId == _service.uid;
          final step = _steps.indexOf(r.status);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                r.statusLabel,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text('Simulated trip · status updates only'),
              const SizedBox(height: 16),
              RideMap(pickup: r.pickup, destination: r.destination),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.my_location),
                      title: Text(r.pickup),
                      subtitle: const Text('Pickup'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(r.destination),
                      subtitle: const Text('Destination'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.directions_car),
                      title: Text(r.vehicle),
                      trailing: Text('PKR ${r.fare}'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (r.driverId.isNotEmpty) ...[
                AssignedDriverCard(details: r.driverDetails),
                const SizedBox(height: 16),
              ],
              if (passenger && r.driverId.isNotEmpty && !r.finished)
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TripChatScreen(rideId: r.id),
                    ),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Message driver'),
                ),
              if (passenger && r.status == 'completed')
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RateDriverScreen(rideId: r.id),
                    ),
                  ),
                  icon: const Icon(Icons.star_outline),
                  label: const Text('Rating and feedback'),
                ),
              Text(
                'Trip progress',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (r.status == 'cancelled')
                const Text('Ride cancelled.')
              else
                for (var i = 0; i < _steps.length; i++)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      i <= step
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: i <= step ? Colors.green : Colors.grey,
                    ),
                    title: Text(_labels[i]),
                  ),
              const SizedBox(height: 16),
              if (_busy) const Center(child: CircularProgressIndicator()),
              if (!_busy &&
                  passenger &&
                  [
                    'requested',
                    'accepted',
                    'on_the_way',
                    'arrived',
                  ].contains(r.status))
                OutlinedButton(
                  onPressed: () => _confirm(
                    'Cancel this ride?',
                    () => _service.cancelRide(r.id),
                  ),
                  child: const Text('Cancel ride'),
                ),
              if (!_busy && passenger && r.finished)
                OutlinedButton(
                  onPressed: () => _confirm(
                    'Permanently remove this ride from both accounts?',
                    () => _service.deleteRide(r.id),
                    close: true,
                  ),
                  child: const Text('Delete ride record'),
                ),
            ],
          );
        },
      ),
    ),
  );
}
