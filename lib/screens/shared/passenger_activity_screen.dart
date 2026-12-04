import 'package:flutter/material.dart';

import '../../models/ride_model.dart';
import '../../widgets/ride_list.dart';

class PassengerActivityScreen extends StatelessWidget {
  final List<RideModel> rides;
  const PassengerActivityScreen({super.key, required this.rides});
  @override
  Widget build(BuildContext context) => RideCards(
    rides: rides.where((ride) => ride.finished).toList(),
    emptyText: 'No completed or cancelled rides yet.',
  );
}
