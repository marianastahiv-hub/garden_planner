import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class MediaStorageRepository {
  Future<String> uploadImage({
    required String userId,
    required String folder,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  });
}

/// Supabase Storage adapter. The configured bucket is public for image display;
/// uploads still need the bucket's INSERT storage.objects policy.
class SupabaseMediaStorageRepository implements MediaStorageRepository {
  SupabaseMediaStorageRepository({
    required this.client,
    this.bucketName = 'garden-images',
  });

  final SupabaseClient client;
  final String bucketName;

  @override
  Future<String> uploadImage({
    required String userId,
    required String folder,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path =
        '$userId/$folder/${DateTime.now().microsecondsSinceEpoch}_$safeName';
    await client.storage
        .from(bucketName)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );
    return client.storage.from(bucketName).getPublicUrl(path);
  }
}

class UnconfiguredMediaStorageRepository implements MediaStorageRepository {
  const UnconfiguredMediaStorageRepository();

  @override
  Future<String> uploadImage({
    required String userId,
    required String folder,
    required String fileName,
    required String contentType,
    required Uint8List bytes,
  }) => throw StateError(
    'Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY to upload photos.',
  );
}
