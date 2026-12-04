import 'package:shared_preferences/shared_preferences.dart';

class DriverPreferences {
  final String uid;
  final bool showMap, showEarnings, newestFirst;

  const DriverPreferences({
    required this.uid,
    this.showMap = true,
    this.showEarnings = true,
    this.newestFirst = true,
  });

  static String _key(String uid, String setting) => 'driver_${uid}_$setting';

  static Future<DriverPreferences> load(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return DriverPreferences(
      uid: uid,
      showMap: prefs.getBool(_key(uid, 'showMap')) ?? true,
      showEarnings: prefs.getBool(_key(uid, 'showEarnings')) ?? true,
      newestFirst: prefs.getBool(_key(uid, 'newestFirst')) ?? true,
    );
  }

  Future<void> set(String setting, bool value) async {
    if (!['showMap', 'showEarnings', 'newestFirst'].contains(setting)) {
      throw ArgumentError('Unknown setting');
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_key(uid, setting), value)) {
      throw StateError('Could not save setting.');
    }
  }
}
