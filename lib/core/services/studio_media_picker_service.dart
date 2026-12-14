import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';

/// In-memory representation of a selected salon banner, storefront, or KYC photo.
class PickedStudioMedia {
  const PickedStudioMedia({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;

  String toDataUrl() => 'data:$mimeType;base64,${base64Encode(bytes)}';
}

/// Abstraction for selecting single or multiple salon banners and KYC documents.
abstract interface class StudioMediaPickerService {
  Future<PickedStudioMedia?> pickSingleFromGallery();
  Future<PickedStudioMedia?> pickSingleFromCamera();
  Future<List<PickedStudioMedia>> pickMultipleFromGallery();
}

/// Platform `image_picker` implementation for salon banner slider and KYC photos.
final class DefaultStudioMediaPickerService
    implements StudioMediaPickerService {
  DefaultStudioMediaPickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedStudioMedia?> pickSingleFromGallery() =>
      _pickSingle(ImageSource.gallery);

  @override
  Future<PickedStudioMedia?> pickSingleFromCamera() =>
      _pickSingle(ImageSource.camera);

  @override
  Future<List<PickedStudioMedia>> pickMultipleFromGallery() async {
    final files = await _picker.pickMultiImage(
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
    );
    final results = <PickedStudioMedia>[];
    for (final file in files) {
      final media = await _fromXFile(file);
      if (media != null) {
        results.add(media);
      }
    }
    return results;
  }

  Future<PickedStudioMedia?> _pickSingle(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
    );
    if (picked == null) return null;
    return _fromXFile(picked);
  }

  Future<PickedStudioMedia?> _fromXFile(XFile file) async {
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;
    final lowerName = file.name.toLowerCase();
    final mimeType = lowerName.endsWith('.png')
        ? 'image/png'
        : lowerName.endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';
    return PickedStudioMedia(
      bytes: bytes,
      filename: file.name.isNotEmpty ? file.name : 'studio_media.jpg',
      mimeType: mimeType,
    );
  }
}

/// Uploads picked studio media to `/api/registration/media`, falling back to a data URI offline.
Future<Result<String>> uploadOrEncodeStudioMedia({
  required PickedStudioMedia media,
  required String mediaRole,
  String? categoryTag,
  ApiClient? apiClient,
}) async {
  if (media.bytes.length > 4 * 1024 * 1024) {
    return const ResultError(
      ValidationFailure('Image must be smaller than 4 MB.'),
    );
  }
  if (apiClient == null) {
    return Success(media.toDataUrl());
  }
  final response = await apiClient.post(
    ApiEndpoints.registrationMedia,
    body: {
      'mediaRole': mediaRole,
      if (categoryTag != null && categoryTag.isNotEmpty)
        'categoryTag': categoryTag,
      'photoBase64': media.toDataUrl(),
      'filename': media.filename,
    },
  );
  return response.fold(
    onFailure: ResultError.new,
    onSuccess: (envelope) {
      final data = extractApiMap(envelope);
      final url =
          (data['mediaUrl'] ?? data['imageUrl'] ?? '') as String;
      if (url.trim().isEmpty) {
        return const ResultError(
          ServerFailure('Server did not return a media URL.'),
        );
      }
      return Success(url.trim());
    },
  );
}
