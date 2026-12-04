import 'package:shared_preferences/shared_preferences.dart';

import 'ride_service.dart';

class PassengerPreferences {
  final String uid;
  final bool showMap, showSavedPlaces;
  final String defaultVehicle;
  const PassengerPreferences({
    required this.uid,
    this.showMap = true,
    this.showSavedPlaces = true,
    this.defaultVehicle = 'Economy',
  });
  static String _key(String uid, String key) => 'passenger_${uid}_$key';
  static Future<PassengerPreferences> load(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final vehicle = prefs.getString(_key(uid, 'vehicle')) ?? 'Economy';
    return PassengerPreferences(
      uid: uid,
      showMap: prefs.getBool(_key(uid, 'map')) ?? true,
      showSavedPlaces: prefs.getBool(_key(uid, 'saved')) ?? true,
      defaultVehicle: RideService.vehicles.contains(vehicle)
          ? vehicle
          : 'Economy',
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final results = await Future.wait([
      prefs.setBool(_key(uid, 'map'), showMap),
      prefs.setBool(_key(uid, 'saved'), showSavedPlaces),
      prefs.setString(_key(uid, 'vehicle'), defaultVehicle),
    ]);
    if (results.contains(false)) {
      throw StateError('Could not save preferences.');
    }
  }
}
