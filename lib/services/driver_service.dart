import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DriverService {
  final _db = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> get _profile =>
      _db.collection('users').doc(uid);

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchProfile() =>
      _profile.snapshots(includeMetadataChanges: true);

  Future<void> _update(Map<String, dynamic> fields) async {
    await _db.runTransaction((tx) async {
      final profile = await tx.get(_profile);
      if (profile.data()?['role'] != 'driver') {
        throw StateError('Driver profile unavailable.');
      }
      tx.update(_profile, fields);
    });
  }

  Future<void> setOnline(bool value) async {
    await _db.runTransaction((tx) async {
      final profile = await tx.get(_profile);
      if (profile.data()?['role'] != 'driver') {
        throw StateError('Driver profile unavailable.');
      }
      final lock = await tx.get(_db.collection('activeRideLocks').doc(uid));
      final rideId = lock.data()?['rideId'] as String?;
      var busy = false;
      if (rideId != null) {
        final ride = await tx.get(_db.collection('rides').doc(rideId));
        busy =
            ride.exists &&
            !['completed', 'cancelled'].contains(ride.data()?['status']);
      }
      tx.update(_profile, {'driverOnline': value});
      tx.set(_db.collection('driverDirectory').doc(uid), {
        'online': value,
        'busy': busy,
      });
    });
  }

  Future<void> updateName(String value) async {
    final name = value.trim();
    if (name.isEmpty || name.length > 80) {
      throw StateError('Enter a name between 1 and 80 characters.');
    }
    await _update({'name': name});
  }
}
