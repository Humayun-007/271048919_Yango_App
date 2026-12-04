import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/location_search.dart';

class DeviceLocationFix {
  final LatLng point;
  final double accuracyMeters;
  const DeviceLocationFix(this.point, this.accuracyMeters);
}

class LocationService {
  Future<LatLng> currentPosition() async => (await currentFix()).point;

  Future<DeviceLocationFix> currentFix() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('Turn on Location in Android Settings and retry.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw StateError('Allow location for Yango in Android app settings.');
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw StateError('Location permission denied. Choose a pickup manually.');
    }
    final LocationSettings settings =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: LocationAccuracy.high,
            forceLocationManager: true,
            distanceFilter: 0,
            timeLimit: const Duration(seconds: 25),
          )
        : const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 25),
          );
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: settings,
      );
      return DeviceLocationFix(
        LatLng(position.latitude, position.longitude),
        position.accuracy,
      );
    } on TimeoutException {
      throw StateError(
        'GPS signal unavailable. Try again outdoors or choose a landmark manually.',
      );
    }
  }

  String? nearestDemoLocation(LatLng point, Iterable<String> names) =>
      LocationSearch.nearest(point, names)?.name;

  String _key() => 'demo_pickup_${FirebaseAuth.instance.currentUser!.uid}';

  Future<void> savePickup(String name) async {
    final key = _key();
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(key, name);
    if (!saved) throw StateError('Unable to save pickup locally.');
  }

  Future<String?> savedPickup() async {
    final key = _key();
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }
}
