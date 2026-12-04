import 'package:flutter/material.dart';

import '../services/ride_service.dart';
import '../utils/app_theme.dart';

class YangoWordmark extends StatelessWidget {
  final bool pro;
  const YangoWordmark({super.key, this.pro = false});
  @override
  Widget build(BuildContext context) => Text(
    pro ? 'yango pro' : 'yango',
    style: TextStyle(
      fontSize: pro ? 25 : 29,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      color: yangoInk,
      letterSpacing: -1.2,
    ),
  );
}

class PlaceSummary extends StatelessWidget {
  final String? pickup, destination;
  final VoidCallback? onPickup, onDestination;
  const PlaceSummary({
    super.key,
    this.pickup,
    this.destination,
    this.onPickup,
    this.onDestination,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        ListTile(
          leading: const Icon(Icons.radio_button_checked, size: 19),
          title: const Text(
            'Pickup',
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
          subtitle: Text(
            pickup ?? 'Choose pickup location',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: yangoInk,
            ),
          ),
          trailing: onPickup != null ? const Icon(Icons.chevron_right) : null,
          onTap: onPickup,
        ),
        const Divider(height: 1, indent: 52, endIndent: 14),
        ListTile(
          leading: const Icon(Icons.location_on_outlined, color: yangoOrange),
          title: const Text(
            'Destination',
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
          subtitle: Text(
            destination ?? 'Choose destination',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: yangoInk,
            ),
          ),
          trailing: onDestination != null
              ? const Icon(Icons.chevron_right)
              : null,
          onTap: onDestination,
        ),
      ],
    ),
  );
}

class VehicleChoices extends StatelessWidget {
  final String? pickup, destination;
  final String selected;
  final ValueChanged<String> onChanged;
  const VehicleChoices({
    super.key,
    this.pickup,
    this.destination,
    required this.selected,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final vehicle in const ['Economy', 'Comfort', 'Bike'])
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: vehicle == 'Bike' ? 0 : 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(vehicle),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selected == vehicle
                      ? const Color(0xFFFFF4E8)
                      : Colors.white,
                  border: Border.all(
                    color: selected == vehicle
                        ? yangoOrange
                        : const Color(0xFFE5E5E5),
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      vehicle == 'Bike'
                          ? Icons.directions_bike
                          : Icons.directions_car_outlined,
                      color: selected == vehicle ? yangoOrange : yangoInk,
                    ),
                    const SizedBox(height: 7),
                    Text(
                      vehicle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      pickup != null &&
                              destination != null &&
                              pickup != destination
                          ? 'PKR ${RideService.estimate(pickup!, destination!, vehicle)}'
                          : '—',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Original route symbol shared by the launch screen and app branding.
class YangoBrandMark extends StatelessWidget {
  final double size;
  const YangoBrandMark({super.key, this.size = 84});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Yango route symbol',
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFB94D00),
        borderRadius: BorderRadius.circular(size * .26),
      ),
      child: const CustomPaint(painter: _RouteMarkPainter()),
    ),
  );
}

class _RouteMarkPainter extends CustomPainter {
  const _RouteMarkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(32, 66)
      ..lineTo(53, 66)
      ..cubicTo(73, 66, 73, 46, 55, 46)
      ..lineTo(45, 46)
      ..cubicTo(30, 46, 30, 28, 49, 28)
      ..lineTo(68, 28);
    canvas.drawPath(path, stroke);
    canvas.drawCircle(const Offset(26, 66), 7, stroke);
    canvas.drawCircle(const Offset(73, 28), 8, Paint()..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RouteMarkPainter oldDelegate) => false;
}
