import 'package:flutter/material.dart';

import '../../utils/user_message.dart';
import '../../services/ride_service.dart';
import '../../widgets/map_widget.dart';
import '../../widgets/yango_ui.dart';
import '../../utils/app_theme.dart';
import 'ride_tracking_screen.dart';

class ConfirmRideScreen extends StatefulWidget {
  final String pickup, destination, vehicle;
  const ConfirmRideScreen({
    super.key,
    required this.pickup,
    required this.destination,
    required this.vehicle,
  });
  @override
  State<ConfirmRideScreen> createState() => _ConfirmRideScreenState();
}

class _ConfirmRideScreenState extends State<ConfirmRideScreen> {
  bool _busy = false;
  Future<void> _request() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final id = await RideService().requestRide(
        widget.pickup,
        widget.destination,
        widget.vehicle,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => RideTrackingScreen(rideId: id)),
        (route) => route.isFirst,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userMessage(
                error,
                fallback: 'Unable to request ride. Check your connection and try again.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Trip summary')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RideMap(
            pickup: widget.pickup,
            destination: widget.destination,
            height: 195,
          ),
          const SizedBox(height: 16),
          PlaceSummary(pickup: widget.pickup, destination: widget.destination),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E8),
              border: Border.all(color: yangoOrange),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.directions_car_outlined, color: yangoOrange),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.vehicle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Text(
                        'Driver assigned after request',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  'PKR ${RideService.estimate(widget.pickup, widget.destination, widget.vehicle)}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Payment method',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.payments_outlined),
              title: Text('Cash'),
              subtitle: Text('Payment preference · no charge'),
              trailing: Icon(Icons.radio_button_checked, color: yangoOrange),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Simulation only. No real vehicle will be dispatched and no payment will be collected.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: _busy ? null : _request,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Request ride'),
            ),
            TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context),
              child: const Text('Back to availability'),
            ),
          ],
        ),
      ),
    ),
  );
}
