import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yango/widgets/assigned_driver_card.dart';

void main() {
  testWidgets('shows saved demo driver and vehicle details', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AssignedDriverCard(
              details: {
                'displayName': 'Demo Driver A',
                'make': 'Toyota',
                'model': 'Corolla',
                'color': 'White',
                'plate': 'DEMO-123',
                'photo': '',
              },
            ),
          ),
        ),
      ),
    );
    expect(find.text('Demo Driver A'), findsOneWidget);
    expect(find.text('Toyota Corolla'), findsOneWidget);
    expect(find.text('Vehicle color: White'), findsOneWidget);
    expect(find.text('DEMO-123'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('older rides without driver snapshot still render', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: AssignedDriverCard(details: null)),
        ),
      ),
    );
    expect(find.text('Assigned driver'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
