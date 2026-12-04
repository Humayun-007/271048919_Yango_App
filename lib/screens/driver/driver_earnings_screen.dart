import 'package:flutter/material.dart';

import '../../models/ride_model.dart';
import '../../models/driver_earnings_summary.dart';
import '../../utils/app_theme.dart';
import '../../widgets/weekly_earnings_chart.dart';

class DriverEarningsScreen extends StatelessWidget {
  final List<RideModel> rides;
  const DriverEarningsScreen({super.key, required this.rides});

  @override
  Widget build(BuildContext context) {
    final stats = DriverEarningsSummary.fromRides(rides);
    final completed = rides.where((r) => r.status == 'completed').toList();
    completed.sort(
      (a, b) => (b.updatedAt ?? b.createdAt ?? DateTime(1970)).compareTo(
        a.updatedAt ?? a.createdAt ?? DateTime(1970),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Earnings', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        const Text('Simulated earnings · no payments collected'),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFEBD7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Today's completed fares"),
              Text(
                'PKR ${stats.todayFare}',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: yangoInk,
                ),
              ),
              Text('${stats.todayCount} completed rides today'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.account_balance_wallet_outlined,
              color: yangoOrange,
            ),
            title: const Text('Total completed fares'),
            subtitle: Text('${stats.totalCount} completed rides'),
            trailing: Text(
              'PKR ${stats.totalFare}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 24),
        WeeklyEarningsChart(rides: rides),
        const SizedBox(height: 24),
        Text('Completed trips', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        if (completed.isEmpty) const Text('No completed trips yet.'),
        for (final ride in completed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                ),
                title: Text('${ride.pickup} → ${ride.destination}'),
                subtitle: Text(ride.vehicle),
                trailing: Text('PKR ${ride.fare}'),
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'Totals use completed ride records still present in Firestore. '
          'Today is based on the recorded completion time and device time zone.',
        ),
      ],
    );
  }
}
