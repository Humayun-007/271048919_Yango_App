import 'package:flutter/material.dart';

import '../../utils/user_message.dart';
import '../../models/ride_model.dart';
import '../../services/ride_service.dart';

class RideDetailsScreen extends StatefulWidget {
  final String rideId;
  const RideDetailsScreen({super.key, required this.rideId});
  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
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
      if (!mounted) return;
      if (close) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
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
      if (mounted) setState(() => _busy = false);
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
    if (yes == true && mounted) await _perform(action, close: close);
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
  static const _actions = {
    'accepted': 'Driver on the way',
    'on_the_way': 'Mark arrived',
    'arrived': 'Start ride',
    'started': 'Complete ride',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ride details')),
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
          final assigned = r.driverId == _service.uid;
          final step = _steps.indexOf(r.status);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                r.statusLabel,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text('Simulated trip · no live dispatch'),
              const SizedBox(height: 16),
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
              if (!_busy && !passenger && r.status == 'requested')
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
