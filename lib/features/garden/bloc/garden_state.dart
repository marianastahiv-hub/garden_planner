import '../../../models/garden_plant.dart';
import '../../../models/garden_gallery_entry.dart';
import '../../../models/garden_task.dart';
import '../../../models/garden_zone.dart';

enum GardenStatus { initial, loading, loaded, failure }

enum GardenImageUploadStatus { idle, uploading, success, failure }

class GardenState {
  const GardenState({
    this.status = GardenStatus.initial,
    this.userId,
    this.zones = const [],
    this.plants = const [],
    this.tasks = const [],
    this.galleryEntries = const [],
    this.errorMessage,
    this.imageUploadStatus = GardenImageUploadStatus.idle,
    this.imageUploadRequestId,
    this.uploadedImageUrl,
    this.imageUploadError,
  });

  final GardenStatus status;
  final String? userId;
  final List<GardenZone> zones;
  final List<GardenPlant> plants;
  final List<GardenTask> tasks;
  final List<GardenGalleryEntry> galleryEntries;
  final String? errorMessage;
  final GardenImageUploadStatus imageUploadStatus;
  final String? imageUploadRequestId;
  final String? uploadedImageUrl;
  final String? imageUploadError;

  GardenState copyWith({
    GardenStatus? status,
    String? userId,
    List<GardenZone>? zones,
    List<GardenPlant>? plants,
    List<GardenTask>? tasks,
    List<GardenGalleryEntry>? galleryEntries,
    String? errorMessage,
    bool clearError = false,
    GardenImageUploadStatus? imageUploadStatus,
    String? imageUploadRequestId,
    String? uploadedImageUrl,
    bool clearUploadedImage = false,
    String? imageUploadError,
    bool clearImageUploadError = false,
  }) => GardenState(
    status: status ?? this.status,
    userId: userId ?? this.userId,
    zones: zones ?? this.zones,
    plants: plants ?? this.plants,
    tasks: tasks ?? this.tasks,
    galleryEntries: galleryEntries ?? this.galleryEntries,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    imageUploadStatus: imageUploadStatus ?? this.imageUploadStatus,
    imageUploadRequestId: imageUploadRequestId ?? this.imageUploadRequestId,
    uploadedImageUrl: clearUploadedImage
        ? null
        : uploadedImageUrl ?? this.uploadedImageUrl,
    imageUploadError: clearImageUploadError
        ? null
        : imageUploadError ?? this.imageUploadError,
  );
}
