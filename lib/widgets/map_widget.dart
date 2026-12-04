import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../utils/demo_locations.dart';

class RideMap extends StatelessWidget {
  final String? pickup, destination;
  final LatLng? devicePosition;
  final double height;
  final Iterable<String> candidatePlaces;
  final ValueChanged<String>? onPlaceSelected;
  const RideMap({
    super.key,
    this.pickup,
    this.destination,
    this.devicePosition,
    this.height = 235,
    this.candidatePlaces = const <String>[],
    this.onPlaceSelected,
  });

  @override
  Widget build(BuildContext context) {
    final start = DemoLocations.points[pickup];
    final end = DemoLocations.points[destination];
    final points = <LatLng>[?start, ?end];
    // Keep the classroom map in Lahore. Outside this region, use manual pickup.
    final device = devicePosition;
    final localDevice =
        device != null && Distance()(device, DemoLocations.center) <= 50000
        ? device
        : null;
    if (localDevice != null) points.add(localDevice);
    final center = points.isEmpty ? DemoLocations.center : points.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: height,
            child: FlutterMap(
              key: ValueKey('$pickup|$destination|$localDevice'),
              options: MapOptions(
                initialCenter: center,
                initialZoom: points.isEmpty
                    ? 11
                    : (localDevice != null ? 15 : 13),
                initialCameraFit: points.length > 1
                    ? CameraFit.coordinates(
                        coordinates: points,
                        padding: const EdgeInsets.all(40),
                        maxZoom: 15,
                      )
                    : null,
                minZoom: 4,
                maxZoom: 19,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.yango.project.yango',
                  maxNativeZoom: 19,
                ),
                if (start != null && end != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [start, end],
                        strokeWidth: 3,
                        color: const Color(0xFFF57C00),
                      ),
                    ],
                  ),
                if (onPlaceSelected != null)
                  MarkerLayer(
                    markers: [
                      for (final name in candidatePlaces)
                        if (name != pickup &&
                            name != destination &&
                            DemoLocations.points.containsKey(name))
                          Marker(
                            point: DemoLocations.points[name]!,
                            width: 32,
                            height: 32,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onPlaceSelected!(name),
                              child: Tooltip(
                                message: name,
                                child: const Icon(
                                  Icons.place_outlined,
                                  color: Color(0xFF555555),
                                  size: 25,
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    if (start != null)
                      Marker(
                        point: start,
                        width: 42,
                        height: 42,
                        child: const Tooltip(
                          message: 'Approximate pickup',
                          child: Icon(
                            Icons.location_on,
                            color: Color(0xFFF57C00),
                            size: 38,
                          ),
                        ),
                      ),
                    if (end != null)
                      Marker(
                        point: end,
                        width: 42,
                        height: 42,
                        child: const Tooltip(
                          message: 'Approximate destination',
                          child: Icon(
                            Icons.flag,
                            color: Colors.black87,
                            size: 34,
                          ),
                        ),
                      ),
                    if (localDevice != null)
                      Marker(
                        point: localDevice,
                        width: 38,
                        height: 38,
                        child: const Tooltip(
                          message: 'Device location',
                          child: Icon(
                            Icons.my_location,
                            color: Colors.blue,
                            size: 30,
                          ),
                        ),
                      ),
                  ],
                ),
                SimpleAttributionLayer.singleLink(
                  text: '© OpenStreetMap contributors',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          start != null && end != null
              ? 'Map preview · straight line, not a road route'
              : 'Map preview · approximate landmarks',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
