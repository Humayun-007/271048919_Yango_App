import 'package:flutter/material.dart';

import '../services/profile_service.dart';
import '../utils/app_theme.dart';

class DemoDriverAvatar extends StatelessWidget {
  final String encoded;
  final double radius;
  const DemoDriverAvatar({super.key, required this.encoded, this.radius = 30});

  @override
  Widget build(BuildContext context) {
    final bytes = encoded.length <= 160000
        ? ProfileService.decode({'data': encoded})
        : null;
    final fallback = Icon(
      Icons.person_outline,
      size: radius,
      color: yangoOrange,
    );
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFFFEBD7),
      child: bytes == null || bytes.isEmpty
          ? fallback
          : ClipOval(
              child: Image.memory(
                bytes,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stack) => fallback,
              ),
            ),
    );
  }
}

class AssignedDriverCard extends StatelessWidget {
  final Map<String, dynamic>? details;
  const AssignedDriverCard({super.key, required this.details});

  String _value(String key) {
    final value = details?[key];
    return value is String && value.trim().isNotEmpty ? value : 'Not provided';
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Your driver', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          Row(
            children: [
              DemoDriverAvatar(
                encoded: details?['photo'] is String
                    ? details!['photo'] as String
                    : '',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      details == null
                          ? 'Assigned driver'
                          : _value('displayName'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'Fictional profile · unverified vehicle details',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (details == null)
            const Text('Driver details are unavailable for this trip.')
          else ...[
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.directions_car_outlined,
                color: yangoOrange,
              ),
              title: Text('${_value('make')} ${_value('model')}'),
              subtitle: Text('Vehicle color: ${_value('color')}'),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBD7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Test registration',
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    _value('plate'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
