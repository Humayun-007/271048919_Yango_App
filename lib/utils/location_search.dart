import 'package:latlong2/latlong.dart';

import 'demo_locations.dart';

class LandmarkMatch {
  final String name;
  final double meters;
  const LandmarkMatch(this.name, this.meters);
}

class LocationSearch {
  static const aliases = <String, String>{
    'Forman Christian College': 'fcc fc college forman university',
    'Allama Iqbal International Airport': 'airport aiiap',
    'Lahore Railway Station': 'railway station train junction',
    'Lahore Fort': 'shahi qila royal fort',
    'Badshahi Mosque': 'badshahi masjid',
    'Shalimar Gardens': 'shalamar bagh shalimar garden',
    'Minar-e-Pakistan': 'minar pakistan',
    'Jilani Park': 'race course racecourse park',
    'Bagh-e-Jinnah': 'lawrence garden jinnah garden',
    'Greater Iqbal Park': 'minto park iqbal park',
    'Fortress Square Mall': 'fortress shopping mall',
    'Lahore Expo Centre': 'expo center exhibition centre',
    'Cantt': 'cantonment cant',
    'Wapda Town': 'wapda town',
  };

  static String normalize(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  static bool matches(String name, String city, String query) {
    final terms = normalize(query).split(' ').where((term) => term.isNotEmpty);
    final haystack = normalize('$name $city ${aliases[name] ?? ''}');
    return terms.every(haystack.contains);
  }

  static bool inRegion(LatLng point) =>
      const Distance()(point, DemoLocations.center) <= 50000;

  static LandmarkMatch? nearest(LatLng point, Iterable<String> names) {
    if (!inRegion(point)) return null;
    const distance = Distance();
    LandmarkMatch? best;
    for (final name in names) {
      final landmark = DemoLocations.points[name];
      if (landmark == null) continue;
      final meters = distance(point, landmark);
      if (best == null || meters < best.meters) {
        best = LandmarkMatch(name, meters);
      }
    }
    return best;
  }

  static String distanceLabel(double meters) => meters < 1000
      ? '${(meters / 10).round() * 10} m'
      : '${(meters / 1000).toStringAsFixed(1)} km';
}
