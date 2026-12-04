import 'package:flutter/material.dart';

import '../models/ride_model.dart';
import '../utils/app_theme.dart';

class DriverRequestCard extends StatelessWidget {
  final RideModel ride;
  final bool busy, accepting;
  final VoidCallback onAccept, onDetails;
  const DriverRequestCard({
    super.key,
    required this.ride,
    required this.busy,
    required this.accepting,
    required this.onAccept,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBD7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.directions_car_outlined,
                  color: yangoOrange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'New request',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(ride.vehicle),
                  ],
                ),
              ),
              Text(
                'PKR ${ride.fare}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          _point(Icons.my_location, 'Pickup', ride.pickup, yangoOrange),
          const SizedBox(height: 10),
          _point(
            Icons.flag_outlined,
            'Destination',
            ride.destination,
            yangoInk,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : onAccept,
            child: accepting
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Accept ride'),
          ),
          TextButton(
            onPressed: busy ? null : onDetails,
            child: const Text('View trip details'),
          ),
        ],
      ),
    ),
  );

  Widget _point(IconData icon, String label, String value, Color color) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color, size: 22),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ],
  );
}
