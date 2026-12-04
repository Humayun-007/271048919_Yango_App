import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  DocumentReference<Map<String, dynamic>> get _profile =>
      FirebaseFirestore.instance.collection('users').doc(uid);
  DocumentReference<Map<String, dynamic>> get _photo =>
      _profile.collection('privateMedia').doc('avatar');

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchPhoto() =>
      _photo.snapshots();
  Future<void> updateName(String value) async {
    final name = value.trim();
    if (name.isEmpty || name.length > 80) {
      throw StateError('Enter a name between 1 and 80 characters.');
    }
    await _profile.update({'name': name});
  }

  Future<void> savePhoto(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > 120000) {
      throw StateError(
        'Choose a smaller image (maximum 120 KB after resizing).',
      );
    }
    await _photo.set({
      'data': base64Encode(bytes),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removePhoto() => _photo.delete();
  static Uint8List? decode(Map<String, dynamic>? data) {
    final encoded = data?['data'];
    if (encoded is! String) return null;
    try {
      return base64Decode(encoded);
    } on FormatException {
      return null;
    }
  }
}
