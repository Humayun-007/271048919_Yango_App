import 'package:flutter/material.dart';

import '../../models/ride_model.dart';
import '../../widgets/ride_list.dart';

class DriverTripsScreen extends StatelessWidget {
  final List<RideModel> rides;
  const DriverTripsScreen({super.key, required this.rides});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My trips', style: Theme.of(context).textTheme.headlineSmall),
            const Text('Manage your current trip and review ride history.'),
          ],
        ),
      ),
      Expanded(
        child: RideCards(
          rides: rides,
          emptyText: 'No accepted rides yet.',
          driver: true,
        ),
      ),
    ],
  );
}
