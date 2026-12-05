import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../features/garden/bloc/garden_bloc.dart';
import '../../features/garden/bloc/garden_event.dart';
import '../../features/garden/bloc/garden_state.dart';

class UploadedProjectImage {
  const UploadedProjectImage({required this.url, required this.fileName});

  final String url;
  final String fileName;
}

abstract final class MediaImagePicker {
  static final ImagePicker _picker = ImagePicker();

  static Future<UploadedProjectImage?> pickAndUpload(
    BuildContext context, {
    required String userId,
    required String folder,
  }) async {
    final bloc = context.read<GardenBloc>();
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1800,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      throw const FormatException('Please choose an image smaller than 5 MB.');
    }
    final extension = file.name.split('.').last.toLowerCase();
    final contentType = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      _ => 'image/jpeg',
    };
    final requestId = DateTime.now().microsecondsSinceEpoch.toString();
    final completion = bloc.stream.firstWhere(
      (state) =>
          state.imageUploadRequestId == requestId &&
          (state.imageUploadStatus == GardenImageUploadStatus.success ||
              state.imageUploadStatus == GardenImageUploadStatus.failure),
    );
    bloc.add(
      GardenImageUploadRequested(
        requestId: requestId,
        userId: userId,
        folder: folder,
        fileName: file.name,
        contentType: contentType,
        bytes: bytes,
      ),
    );
    final state = await completion;
    if (state.imageUploadStatus == GardenImageUploadStatus.failure) {
      throw StateError(state.imageUploadError ?? 'Photo upload failed.');
    }
    return UploadedProjectImage(
      url: state.uploadedImageUrl!,
      fileName: file.name,
    );
  }
}
