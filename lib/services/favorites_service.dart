import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sqflite/sqflite.dart';

import '../models/favorite_model.dart';

/// Account-scoped SQLite cache and persistent outbox for favorite places.
class FavoritesService {
  FavoritesService(this.uid);
  final String uid;
  static final Future<Database> _database = openDatabase(
    'yango_favorites.db',
    version: 1,
    onCreate: (db, _) => db.execute('''CREATE TABLE favorites (
      uid TEXT NOT NULL, id TEXT NOT NULL, label TEXT NOT NULL,
      place TEXT NOT NULL, pending INTEGER NOT NULL, deleted INTEGER NOT NULL,
      PRIMARY KEY (uid, id))'''),
  );
  static final Set<String> _syncing = {};
  CollectionReference<Map<String, dynamic>> get _cloud => FirebaseFirestore
      .instance
      .collection('users')
      .doc(uid)
      .collection('favorites');

  void _checkAccount() {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Account changed. Open favorites again.');
    }
  }

  Future<List<FavoriteModel>> list({bool pendingOnly = false}) async {
    _checkAccount();
    final db = await _database;
    final rows = await db.query(
      'favorites',
      where: pendingOnly
          ? 'uid = ? AND pending = 1'
          : 'uid = ? AND deleted = 0',
      whereArgs: [uid],
      orderBy: 'label COLLATE NOCASE',
    );
    return rows.map(FavoriteModel.fromRow).toList();
  }

  Future<void> save(String label, String place, {String? id}) async {
    _checkAccount();
    final item = FavoriteModel(
      id: id ?? _cloud.doc().id,
      label: label.trim(),
      place: place,
      pending: true,
    );
    final db = await _database;
    await db.insert(
      'favorites',
      item.toRow(uid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> remove(FavoriteModel item) async {
    _checkAccount();
    final db = await _database;
    await db.update(
      'favorites',
      {'deleted': 1, 'pending': 1},
      where: 'uid = ? AND id = ?',
      whereArgs: [uid, item.id],
    );
  }

  /// Writes require a server transaction; if offline, SQLite retains the outbox.
  /// Pending local edits win when uploaded. Otherwise server data is authoritative.
  Future<void> sync() async {
    _checkAccount();
    if (!_syncing.add(uid)) return;
    try {
      final db = await _database;
      final pending = await list(pendingOnly: true);
      // Confirm connectivity before starting writes; never erase the cache on failure.
      await _cloud
          .limit(1)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 8));
      for (final item in pending) {
        _checkAccount();
        final ref = _cloud.doc(item.id);
        await FirebaseFirestore.instance.runTransaction(
          (tx) async {
            if (item.deleted) {
              tx.delete(ref);
            } else {
              tx.set(ref, {'label': item.label, 'place': item.place});
            }
          },
          timeout: const Duration(seconds: 10),
          maxAttempts: 2,
        );
        // Do not clear a different local edit if it arrived while syncing.
        final args = [
          uid,
          item.id,
          item.label,
          item.place,
          item.deleted ? 1 : 0,
        ];
        const match =
            'uid = ? AND id = ? AND label = ? AND place = ? AND deleted = ?';
        if (item.deleted) {
          await db.delete('favorites', where: match, whereArgs: args);
        } else {
          await db.update(
            'favorites',
            {'pending': 0},
            where: match,
            whereArgs: args,
          );
        }
      }
      _checkAccount();
      final remote = await _cloud
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 8));
      await db.transaction((txn) async {
        await txn.delete(
          'favorites',
          where: 'uid = ? AND pending = 0',
          whereArgs: [uid],
        );
        for (final doc in remote.docs) {
          final data = doc.data();
          if (data['label'] is! String || data['place'] is! String) continue;
          final item = FavoriteModel(
            id: doc.id,
            label: data['label'] as String,
            place: data['place'] as String,
          );
          await txn.insert(
            'favorites',
            item.toRow(uid),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      });
    } finally {
      _syncing.remove(uid);
    }
  }
}
