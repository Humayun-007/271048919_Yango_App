import 'ride_model.dart';

class DriverEarningsSummary {
  final int todayFare, totalFare, todayCount, totalCount;
  const DriverEarningsSummary(
    this.todayFare,
    this.totalFare,
    this.todayCount,
    this.totalCount,
  );

  factory DriverEarningsSummary.fromRides(
    List<RideModel> rides, {
    DateTime? now,
  }) {
    final day = (now ?? DateTime.now()).toLocal();
    var todayFare = 0, totalFare = 0, todayCount = 0, totalCount = 0;
    for (final ride in rides.where((r) => r.status == 'completed')) {
      totalFare += ride.fare;
      totalCount++;
      final date = ride.updatedAt?.toLocal();
      if (date != null &&
          date.year == day.year &&
          date.month == day.month &&
          date.day == day.day) {
        todayFare += ride.fare;
        todayCount++;
      }
    }
    return DriverEarningsSummary(todayFare, totalFare, todayCount, totalCount);
  }
}
