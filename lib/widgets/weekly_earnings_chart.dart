import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/ride_model.dart';
import '../utils/app_theme.dart';

class WeeklyEarningsChart extends StatelessWidget {
  final List<RideModel> rides;
  const WeeklyEarningsChart({super.key, required this.rides});
  static List<int> totals(List<RideModel> rides, DateTime now) {
    final local = now.toLocal();
    return List.generate(7, (i) {
      final day = DateTime(local.year, local.month, local.day - 6 + i);
      return rides
          .where((r) {
            final d = r.updatedAt?.toLocal();
            return r.status == 'completed' &&
                d != null &&
                d.year == day.year &&
                d.month == day.month &&
                d.day == day.day;
          })
          .fold<int>(0, (sum, r) => sum + r.fare);
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final values = totals(rides, now);
    final max = values.fold<int>(0, (a, b) => a > b ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Last 7 days • PKR',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 170,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: max == 0 ? 100 : max * 1.25,
                  borderData: FlBorderData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  barGroups: List.generate(
                    7,
                    (i) => BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: values[i].toDouble(),
                          color: yangoOrange,
                          width: 16,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < 7; i++)
                  Text(
                    '${DateTime(now.year, now.month, now.day - 6 + i).day}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text('7-day total: PKR ${values.fold<int>(0, (a, b) => a + b)}'),
            const Text('Tap a bar to view the daily fare total.'),
          ],
        ),
      ),
    );
  }
}
