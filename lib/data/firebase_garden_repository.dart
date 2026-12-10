import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/garden_gallery_entry.dart';
import '../models/garden_plant.dart';
import '../models/garden_task.dart';
import '../models/garden_zone.dart';
import 'garden_repository.dart';

/// Firebase Cloud Firestore adapter for the provider-independent garden repo.
/// Each user's records live in their own subcollections under /users/{uid}.
class FirebaseGardenRepository implements GardenRepository {
  FirebaseGardenRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // The last snapshot seen by this repository lets us send only changed
  // documents. Firestore can queue those writes while the device is offline.
  final Map<String, GardenData> _lastKnownData = {};

  CollectionReference<Map<String, dynamic>> _collection(
    String userId,
    String name,
  ) => _firestore.collection('users').doc(userId).collection(name);

  @override
  Future<GardenData?> load({required String userId}) async {
    final snapshots = await Future.wait([
      _collection(userId, 'zones').get(),
      _collection(userId, 'plants').get(),
      _collection(userId, 'tasks').get(),
      _collection(userId, 'galleryEntries').get(),
    ]);
    final hasAnyRecords = snapshots.any((snapshot) => snapshot.docs.isNotEmpty);
    if (!hasAnyRecords) {
      final empty = const GardenData(
        zones: [],
        plants: [],
        tasks: [],
        galleryEntries: [],
      );
      _lastKnownData[userId] = empty;
      return null;
    }

    final data = GardenData(
      zones: snapshots[0].docs
          .map((doc) => GardenZone.fromJson({...doc.data(), 'id': doc.id}))
          .toList(),
      plants: snapshots[1].docs
          .map((doc) => GardenPlant.fromJson({...doc.data(), 'id': doc.id}))
          .toList(),
      tasks: snapshots[2].docs
          .map((doc) => GardenTask.fromJson({...doc.data(), 'id': doc.id}))
          .toList(),
      galleryEntries: snapshots[3].docs
          .map(
            (doc) => GardenGalleryEntry.fromJson({...doc.data(), 'id': doc.id}),
          )
          .toList(),
    );
    _lastKnownData[userId] = data;
    return data;
  }

  @override
  Future<void> save({required String userId, required GardenData data}) async {
    final collections = <String, List<Map<String, Object?>>>{
      'zones': data.zones.map((item) => item.toJson()).toList(),
      'plants': data.plants.map((item) => item.toJson()).toList(),
      'tasks': data.tasks.map((item) => item.toJson()).toList(),
      'galleryEntries': data.galleryEntries
          .map((item) => item.toJson())
          .toList(),
    };
    final previous = _lastKnownData[userId];
    final previousCollections = previous == null
        ? <String, List<Map<String, Object?>>>{}
        : _serialize(previous);
    final batch = _firestore.batch();

    for (final name in collections.keys) {
      final collection = _collection(userId, name);
      final records = collections[name]!;
      final recordsById = {
        for (final record in records) record['id'] as String: record,
      };
      final oldRecordsById = {
        for (final record in previousCollections[name] ?? <Map<String, Object?>>[])
          record['id'] as String: record,
      };

      // Delete only records we previously loaded and that are now absent.
      // This avoids a network read before a queued offline write.
      for (final oldId in oldRecordsById.keys) {
        if (!recordsById.containsKey(oldId)) {
          batch.delete(collection.doc(oldId));
        }
      }
      for (final record in records) {
        final id = record['id'] as String;
        if (_mapsEqual(oldRecordsById[id], record)) continue;
        batch.set(collection.doc(id), Map<String, dynamic>.from(record));
      }
    }
    _lastKnownData[userId] = data;
    try {
      // Firestore keeps this write in its local queue while offline and sends
      // it when connectivity returns. Keep the optimistic snapshot so later
      // edits can be diffed without waiting for the server acknowledgement.
      await batch.commit();
    } catch (_) {
      if (identical(_lastKnownData[userId], data)) {
        if (previous == null) {
          _lastKnownData.remove(userId);
        } else {
          _lastKnownData[userId] = previous;
        }
      }
      rethrow;
    }
  }

  Map<String, List<Map<String, Object?>>> _serialize(GardenData data) => {
    'zones': data.zones.map((item) => item.toJson()).toList(),
    'plants': data.plants.map((item) => item.toJson()).toList(),
    'tasks': data.tasks.map((item) => item.toJson()).toList(),
    'galleryEntries': data.galleryEntries
        .map((item) => item.toJson())
        .toList(),
  };

  bool _mapsEqual(Map<String, Object?>? first, Map<String, Object?> second) {
    return first != null && jsonEncode(first) == jsonEncode(second);
  }
}
