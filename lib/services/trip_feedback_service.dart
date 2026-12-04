import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TripFeedbackService {
  static const passengerMessages = [
    'Ready for pickup',
    'Thank you',
    'Please check the trip status',
  ];
  static const driverMessages = ['On my way', 'I have arrived', 'Thank you'];
  static const reviewOptions = [
    'Good experience',
    'Smooth trip',
    'Needs improvement',
  ];
  String get uid => FirebaseAuth.instance.currentUser!.uid;
  DocumentReference<Map<String, dynamic>> _ref(String id) =>
      FirebaseFirestore.instance.collection('rides').doc(id);
  Stream<DocumentSnapshot<Map<String, dynamic>>> watch(String id) =>
      _ref(id).snapshots();

  Future<void> send(String id, String text) async {
    final user = uid;
    final ref = _ref(id);
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final data = (await tx.get(ref)).data();
      if (data == null ||
          ![
            'accepted',
            'on_the_way',
            'arrived',
            'started',
          ].contains(data['status'])) {
        throw StateError('Chat is closed.');
      }
      final passenger = data['passengerId'] == user;
      final driver = data['driverId'] == user;
      if ((!passenger && !driver) ||
          !(passenger ? passengerMessages : driverMessages).contains(text)) {
        throw StateError('Message not allowed.');
      }
      final messages = List<dynamic>.from(data['tripMessages'] as List? ?? []);
      if (messages.length >= 40) {
        throw StateError('Demo message limit reached.');
      }
      messages.add({'senderId': user, 'text': text});
      tx.update(ref, {'tripMessages': messages});
    });
  }

  Future<void> rate(String id, int stars, String review) async {
    final user = uid;
    final ref = _ref(id);
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final data = (await tx.get(ref)).data();
      if (data == null ||
          data['passengerId'] != user ||
          data['status'] != 'completed' ||
          data.containsKey('tripRating')) {
        throw StateError('Only one rating per completed trip is allowed.');
      }
      if (stars < 1 || stars > 5 || !reviewOptions.contains(review)) {
        throw StateError('Choose a rating and review.');
      }
      tx.update(ref, {
        'tripRating': {'stars': stars, 'review': review},
      });
    });
  }
}
