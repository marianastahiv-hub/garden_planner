import 'garden_repository.dart';

/// Lightweight adapter used only when Firebase services are disabled.
class InMemoryGardenRepository implements GardenRepository {
  final Map<String, GardenData> _gardens = {};

  @override
  Future<GardenData?> load({required String userId}) async => _gardens[userId];

  @override
  Future<void> save({required String userId, required GardenData data}) async {
    _gardens[userId] = data;
  }
}
