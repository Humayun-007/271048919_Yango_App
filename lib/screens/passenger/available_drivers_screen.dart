import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/ride_service.dart';
import '../../widgets/map_widget.dart';
import '../../utils/app_theme.dart';
import 'confirm_ride_screen.dart';

class AvailableDriversScreen extends StatefulWidget {
  final String pickup, destination, vehicle;
  const AvailableDriversScreen({
    super.key,
    required this.pickup,
    required this.destination,
    required this.vehicle,
  });
  @override
  State<AvailableDriversScreen> createState() => _AvailableDriversScreenState();
}

class _AvailableDriversScreenState extends State<AvailableDriversScreen> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _drivers;
  @override
  void initState() {
    super.initState();
    _drivers = FirebaseFirestore.instance
        .collection('driverDirectory')
        .where('online', isEqualTo: true)
        .where('busy', isEqualTo: false)
        .snapshots(includeMetadataChanges: true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Driver availability')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RideMap(
            pickup: widget.pickup,
            destination: widget.destination,
            height: 200,
          ),
          const SizedBox(height: 16),
          Text(
            '${widget.vehicle} ride',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Availability preview · registered accounts marked online and not assigned to a trip.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 14),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _drivers,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Could not check availability. Reconnect or continue to the trip summary.',
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data!;
              if (data.metadata.isFromCache) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Availability is not confirmed. Reconnect to see the current list.',
                    ),
                  ),
                );
              }
              if (data.docs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No accounts are currently marked available. You can still submit a simulated ride request.',
                    ),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${data.docs.length} available accounts',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < data.docs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFEBD7),
                            child: Icon(
                              Icons.person_outline,
                              color: yangoOrange,
                            ),
                          ),
                          title: Text('Driver ${i + 1}'),
                          subtitle: const Text(
                            'Marked available · no active booking',
                          ),
                          trailing: const Icon(
                            Icons.check_circle_outline,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Estimated fare: PKR ${RideService.estimate(widget.pickup, widget.destination, widget.vehicle)}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Driver details appear after acceptance. Availability is simulated; no live dispatch.',
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ConfirmRideScreen(
                pickup: widget.pickup,
                destination: widget.destination,
                vehicle: widget.vehicle,
              ),
            ),
          ),
          child: const Text('Review trip'),
        ),
      ),
    ),
  );
}
