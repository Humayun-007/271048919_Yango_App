import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:yango/utils/demo_locations.dart';
import 'package:yango/utils/location_search.dart';

void main() {
  test('expanded catalogue preserves original points', () {
    expect(DemoLocations.points.length, 34);
    expect(DemoLocations.points.containsKey('Gulberg'), isTrue);
    expect(DemoLocations.points.containsKey('Lahore Expo Centre'), isTrue);
  });
  test('search handles aliases, punctuation and case', () {
    expect(
      LocationSearch.matches('Jilani Park', 'Lahore', 'RACE COURSE'),
      isTrue,
    );
    expect(
      LocationSearch.matches('Minar-e-Pakistan', 'Lahore', 'minar pakistan'),
      isTrue,
    );
    expect(
      LocationSearch.matches('Lahore Expo Centre', 'Lahore', 'expo center'),
      isTrue,
    );
    expect(
      LocationSearch.matches('Gulberg', 'Lahore', 'unknown street'),
      isFalse,
    );
  });
  test('nearest calculation only uses supported choices', () {
    final point = DemoLocations.points['Amanah Mall']!;
    final match = LocationSearch.nearest(point, ['Amanah Mall', 'Gulberg']);
    expect(match?.name, 'Amanah Mall');
    expect(match?.meters, closeTo(0, 1));
    expect(LocationSearch.nearest(point, ['not supported']), isNull);
    expect(LocationSearch.nearest(const LatLng(0, 0), ['Gulberg']), isNull);
  });
}
