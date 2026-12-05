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
    if (!hasAnyRecords) return null;

    return GardenData(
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
    final names = collections.keys.toList();
    final existing = await Future.wait(
      names.map((name) => _collection(userId, name).get()),
    );
    final batch = _firestore.batch();

    for (var index = 0; index < names.length; index++) {
      final collection = _collection(userId, names[index]);
      final records = collections[names[index]]!;
      final currentIds = records
          .map((record) => record['id'] as String)
          .toSet();
      for (final document in existing[index].docs) {
        if (!currentIds.contains(document.id)) batch.delete(document.reference);
      }
      for (final record in records) {
        final id = record['id'] as String;
        batch.set(collection.doc(id), Map<String, dynamic>.from(record));
      }
    }
    await batch.commit();
  }
}
