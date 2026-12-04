import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/ride_model.dart';

class RideService {
  final _rides = FirebaseFirestore.instance.collection('rides');
  final _locks = FirebaseFirestore.instance.collection('activeRideLocks');
  final _directory = FirebaseFirestore.instance.collection('driverDirectory');
  String get uid => FirebaseAuth.instance.currentUser!.uid;

  static const vehicles = ['Economy', 'Comfort', 'Bike', 'Rickshaw'];
  static const nextStatus = {
    'accepted': 'on_the_way',
    'on_the_way': 'arrived',
    'arrived': 'started',
    'started': 'completed',
  };

  // Fictional zones for classroom fare demonstrations, not real distances.
  static int _zone(String name) {
    if ([
      'DHA Phase 5',
      'Cantt',
      'Askari 10',
      'Allama Iqbal International Airport',
    ].contains(name)) {
      return 1;
    }
    if ([
      'Johar Town',
      'Emporium Mall',
      'Bahria Town',
      'Model Town',
      'Garden Town',
      'Packages Mall',
    ].contains(name)) {
      return 2;
    }
    return 0;
  }

  static int estimate(String pickup, String destination, String vehicle) {
    if (pickup == destination) return 0;
    final base = switch (vehicle) {
      'Comfort' => 350,
      'Bike' => 120,
      'Rickshaw' => 180,
      _ => 250,
    };
    return base + (_zone(pickup) == _zone(destination) ? 50 : 150);
  }

  Stream<List<RideModel>> _watch(Query<Map<String, dynamic>> query) {
    return query.snapshots().map((snapshot) {
      final rides = snapshot.docs.map(RideModel.fromDoc).toList();
      final pending = DateTime.utc(9999);
      rides.sort(
        (a, b) => (b.createdAt ?? pending).compareTo(a.createdAt ?? pending),
      );
      return rides;
    });
  }

  Stream<List<RideModel>> passengerRides() =>
      _watch(_rides.where('passengerId', isEqualTo: uid));
  Stream<List<RideModel>> availableRides() =>
      _watch(_rides.where('status', isEqualTo: 'requested'));
  Stream<List<RideModel>> driverRides() =>
      _watch(_rides.where('driverId', isEqualTo: uid));

  Stream<RideModel?> watchRide(String id) => _rides
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? RideModel.fromDoc(doc) : null);

  // A persistent per-account pointer serializes booking/acceptance.
  // Terminal or deleted rides do not block the next booking.
  Future<void> _checkFree(Transaction tx, String user) async {
    final lock = await tx.get(_locks.doc(user));
    final previousId = lock.data()?['rideId'] as String?;
    if (previousId == null) {
      return;
    }
    final previous = await tx.get(_rides.doc(previousId));
    final status = previous.data()?['status'];
    if (previous.exists && status != 'completed' && status != 'cancelled') {
      throw StateError('Finish or cancel your current ride first.');
    }
  }

  Future<String> requestRide(
    String pickup,
    String destination,
    String vehicle,
  ) async {
    final fare = estimate(pickup, destination, vehicle);
    if (fare == 0 || !vehicles.contains(vehicle)) {
      throw StateError('Choose two different locations and a vehicle.');
    }
    final ref = _rides.doc();
    final passenger = uid;
    await FirebaseFirestore.instance.runTransaction((tx) async {
      await _checkFree(tx, passenger);
      tx.set(ref, {
        'passengerId': passenger,
        'driverId': '',
        'pickup': pickup,
        'destination': destination,
        'vehicle': vehicle,
        'fare': fare,
        'status': 'requested',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(_locks.doc(passenger), {'rideId': ref.id});
    });
    return ref.id;
  }

  Future<void> acceptRide(String id) async {
    final ref = _rides.doc(id);
    final driver = uid;
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final doc = await tx.get(ref);
      final data = doc.data();
      if (data == null ||
          data['status'] != 'requested' ||
          data['driverId'] != '') {
        throw StateError('This ride is no longer available.');
      }
      final profile = await tx.get(
        FirebaseFirestore.instance.collection('users').doc(driver),
      );
      if (profile.data()?['driverOnline'] != true) {
        throw StateError('Go online before accepting a ride.');
      }
      await _checkFree(tx, driver);
      final details = await tx.get(
        FirebaseFirestore.instance
            .collection('users')
            .doc(driver)
            .collection('driverTripDetails')
            .doc('card'),
      );
      if (!details.exists || details.data() == null) {
        throw StateError('First save Driver & vehicle details in Account.');
      }
      tx.set(_locks.doc(driver), {'rideId': id});
      tx.set(_directory.doc(driver), {'online': true, 'busy': true});
      tx.update(ref, {
        'driverId': driver,
        'status': 'accepted',
        'directoryTracked': true,
        'driverDetails': details.data()!,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> advanceRide(String id, String expectedStatus) async {
    final next = nextStatus[expectedStatus];
    if (next == null) throw StateError('No further status available.');
    final ref = _rides.doc(id);
    final driver = uid;
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final doc = await tx.get(ref);
      final d = doc.data();
      if (d == null ||
          d['driverId'] != driver ||
          d['status'] != expectedStatus) {
        throw StateError('Ride status changed. Try again.');
      }
      if (next == 'completed') {
        final profile = await tx.get(
          FirebaseFirestore.instance.collection('users').doc(driver),
        );
        tx.set(_directory.doc(driver), {
          'online': profile.data()?['driverOnline'] == true,
          'busy': false,
        });
      }
      tx.update(ref, {
        'status': next,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> cancelRide(String id) async {
    final ref = _rides.doc(id);
    final user = uid;
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final doc = await tx.get(ref);
      final d = doc.data();
      if (d == null ||
          d['passengerId'] != user ||
          ![
            'requested',
            'accepted',
            'on_the_way',
            'arrived',
          ].contains(d['status'])) {
        throw StateError('This ride can no longer be cancelled.');
      }
      final driver = d['driverId'] as String?;
      if (d['directoryTracked'] == true &&
          driver != null &&
          driver.isNotEmpty) {
        tx.update(_directory.doc(driver), {'busy': false});
      }
      tx.update(ref, {
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> deleteRide(String id) => _rides.doc(id).delete();
}
