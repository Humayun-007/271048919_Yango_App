import 'package:flutter/material.dart';

import '../../utils/user_message.dart';
import '../../models/ride_model.dart';
import '../../services/driver_preferences.dart';
import '../../services/ride_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/driver_request_card.dart';
import '../../widgets/map_widget.dart';
import 'active_ride_screen.dart';
import '../../models/driver_earnings_summary.dart';

class DriverRequestsScreen extends StatefulWidget {
  final String name;
  final bool online, availabilityBusy, profileFromCache;
  final ValueChanged<bool> onAvailabilityChanged;
  final List<RideModel> rides;
  final Stream<List<RideModel>> available;
  final DriverPreferences preferences;
  const DriverRequestsScreen({
    super.key,
    required this.name,
    required this.online,
    required this.availabilityBusy,
    required this.profileFromCache,
    required this.onAvailabilityChanged,
    required this.rides,
    required this.available,
    required this.preferences,
  });

  @override
  State<DriverRequestsScreen> createState() => _DriverRequestsScreenState();
}

class _DriverRequestsScreenState extends State<DriverRequestsScreen> {
  final _service = RideService();
  String? _accepting;

  void _open(String id) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ActiveRideScreen(rideId: id)));
  }

  Future<void> _accept(RideModel ride) async {
    if (_accepting != null ||
        !widget.online ||
        widget.profileFromCache ||
        widget.rides.any((r) => !r.finished)) {
      return;
    }
    setState(() => _accepting = ride.id);
    try {
      await _service.acceptRide(ride.id);
      if (mounted) {
        _open(ride.id);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userMessage(
                error,
                fallback: 'Could not accept ride. Check your connection or refresh the requests.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _accepting = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.rides.where((r) => !r.finished).toList();
    final current = active.isEmpty ? null : active.first;
    final stats = DriverEarningsSummary.fromRides(widget.rides);
    final canReceive =
        widget.online && !widget.profileFromCache && current == null;
    final status = current != null
        ? 'Active trip'
        : widget.profileFromCache
        ? 'Connection unavailable'
        : widget.online
        ? 'Online'
        : 'Offline';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Hello, ${widget.name}',
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        const Text('Simulation mode · trip management'),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 13,
                  color: canReceive
                      ? Colors.green
                      : current != null
                      ? yangoOrange
                      : Colors.grey,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        status,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        current != null
                            ? 'Finish your trip before accepting another.'
                            : widget.profileFromCache
                            ? 'Reconnect to change availability.'
                            : widget.online
                            ? 'Ready for simulated ride requests'
                            : 'Go online to receive requests',
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: widget.online,
                  onChanged:
                      widget.availabilityBusy ||
                          widget.profileFromCache ||
                          _accepting != null ||
                          current != null
                      ? null
                      : widget.onAvailabilityChanged,
                ),
              ],
            ),
          ),
        ),
        if (widget.availabilityBusy) const LinearProgressIndicator(),
        const SizedBox(height: 12),
        if (widget.preferences.showEarnings) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBD7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Today's completed fares"),
                      Text(
                        'PKR ${stats.todayFare}',
                        style: const TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text('${stats.todayCount} completed rides'),
                    ],
                  ),
                ),
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: yangoOrange,
                  size: 34,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (widget.preferences.showMap) ...[
          RideMap(
            pickup: current?.pickup,
            destination: current?.destination,
            height: 230,
          ),
          const SizedBox(height: 16),
        ],
        if (current != null) ...[
          Text(
            'Your active trip',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.directions_car, color: yangoOrange),
              title: Text('${current.pickup} → ${current.destination}'),
              subtitle: Text(current.statusLabel),
              trailing: Text('PKR ${current.fare}'),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => _open(current.id),
            icon: const Icon(Icons.navigation_outlined),
            label: const Text('Continue active trip'),
          ),
        ] else if (!canReceive) ...[
          const SizedBox(height: 12),
          Icon(Icons.power_settings_new, size: 38, color: Colors.grey.shade600),
          const SizedBox(height: 8),
          Text(
            widget.profileFromCache
                ? 'Reconnect to receive requests'
                : 'You are offline',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'No new requests are shown while unavailable.',
            textAlign: TextAlign.center,
          ),
        ] else ...[
          Text(
            'Available rides',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          StreamBuilder<List<RideModel>>(
            stream: widget.available,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Unable to load requests. Check your connection.',
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final requests = snapshot.data!
                  .where(
                    (r) =>
                        r.passengerId != _service.uid &&
                        r.status == 'requested',
                  )
                  .toList();
              requests.sort((a, b) {
                final x = a.createdAt ?? DateTime.utc(9999);
                final y = b.createdAt ?? DateTime.utc(9999);
                return widget.preferences.newestFirst
                    ? y.compareTo(x)
                    : x.compareTo(y);
              });
              if (requests.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.radar, size: 44, color: yangoOrange),
                      SizedBox(height: 10),
                      Text(
                        'Searching for rides',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'New requests will appear here automatically.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  for (final ride in requests)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DriverRequestCard(
                        key: ValueKey(ride.id),
                        ride: ride,
                        busy: _accepting != null || widget.availabilityBusy,
                        accepting: _accepting == ride.id,
                        onAccept: () => _accept(ride),
                        onDetails: () => _open(ride.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        const SizedBox(height: 12),
        const Text(
          'No real vehicle dispatch or payment collection.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
