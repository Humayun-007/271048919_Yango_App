import 'package:flutter_test/flutter_test.dart';
import 'package:yango/models/location_model.dart';

void main() {
  test('Location model parses JSON correctly', () {
    final location = LocationModel.fromJson({
      'id': 1,
      'name': 'Gulberg',
      'city': 'Lahore',
    });

    expect(location.id, 1);
    expect(location.name, 'Gulberg');
    expect(location.city, 'Lahore');
  });
}
