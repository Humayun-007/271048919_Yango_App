import 'package:cloud_firestore/cloud_firestore.dart';

class RideModel {
  final String id, passengerId, driverId, pickup, destination, vehicle, status;
  final int fare;
  final Map<String, dynamic>? driverDetails;
  final DateTime? createdAt, updatedAt;

  const RideModel({
    required this.id,
    required this.passengerId,
    required this.driverId,
    required this.pickup,
    required this.destination,
    required this.vehicle,
    required this.status,
    required this.fare,
    this.createdAt,
    this.updatedAt,
    this.driverDetails,
  });

  factory RideModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return RideModel(
      id: doc.id,
      passengerId: d['passengerId'] as String,
      driverId: d['driverId'] as String,
      pickup: d['pickup'] as String,
      destination: d['destination'] as String,
      vehicle: d['vehicle'] as String,
      status: d['status'] as String,
      fare: (d['fare'] as num).toInt(),
      driverDetails: d['driverDetails'] is Map
          ? Map<String, dynamic>.from(d['driverDetails'] as Map)
          : null,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  bool get finished => status == 'completed' || status == 'cancelled';

  String get statusLabel => switch (status) {
    'requested' => 'Searching for driver',
    'accepted' => 'Driver accepted',
    'on_the_way' => 'Driver on the way',
    'arrived' => 'Driver arrived',
    'started' => 'Ride started',
    'completed' => 'Completed',
    'cancelled' => 'Cancelled',
    _ => status,
  };
}
