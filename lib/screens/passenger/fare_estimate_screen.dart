import 'package:flutter/material.dart';

import '../../widgets/map_widget.dart';
import '../../widgets/yango_ui.dart';
import 'available_drivers_screen.dart';

class FareEstimateScreen extends StatefulWidget {
  final String pickup, destination, vehicle;
  const FareEstimateScreen({
    super.key,
    required this.pickup,
    required this.destination,
    required this.vehicle,
  });
  @override
  State<FareEstimateScreen> createState() => _FareEstimateScreenState();
}

class _FareEstimateScreenState extends State<FareEstimateScreen> {
  late String _vehicle;
  @override
  void initState() {
    super.initState();
    _vehicle = widget.vehicle;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Fare estimate')),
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
          PlaceSummary(pickup: widget.pickup, destination: widget.destination),
          const SizedBox(height: 18),
          const Text(
            'Choose your ride',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          VehicleChoices(
            pickup: widget.pickup,
            destination: widget.destination,
            selected: _vehicle,
            onChanged: (value) => setState(() => _vehicle = value),
          ),
          const SizedBox(height: 14),
          const Text(
            'Estimated using local fare zones. Live arrival times are unavailable.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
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
              builder: (_) => AvailableDriversScreen(
                pickup: widget.pickup,
                destination: widget.destination,
                vehicle: _vehicle,
              ),
            ),
          ),
          child: const Text('View driver availability'),
        ),
      ),
    ),
  );
}
