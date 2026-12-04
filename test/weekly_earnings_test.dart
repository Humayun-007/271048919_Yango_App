import 'package:flutter_test/flutter_test.dart';
import 'package:yango/models/ride_model.dart';
import 'package:yango/widgets/weekly_earnings_chart.dart';

RideModel sample(String status, int fare, DateTime day) => RideModel(
  id: '$status-$fare',
  passengerId: 'p',
  driverId: 'd',
  pickup: 'Gulberg',
  destination: 'Johar Town',
  vehicle: 'Economy',
  status: status,
  fare: fare,
  updatedAt: day,
);
void main() {
  test(
    'weekly totals count only completed rides in the local seven-day window',
    () {
      final now = DateTime(2026, 12, 3, 12);
      expect(
        WeeklyEarningsChart.totals([
          sample('completed', 500, DateTime(2026, 12, 3)),
          sample('completed', 300, DateTime(2026, 11, 27)),
          sample('cancelled', 900, now),
          sample('completed', 700, DateTime(2026, 11, 26)),
        ], now),
        [300, 0, 0, 0, 0, 0, 500],
      );
    },
  );
}
