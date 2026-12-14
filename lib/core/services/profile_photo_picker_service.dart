import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';

/// In-memory representation of a user-selected profile photo.
class PickedProfilePhoto {
  const PickedProfilePhoto({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;

  String toDataUrl() => 'data:$mimeType;base64,${base64Encode(bytes)}';
}

/// Abstraction for selecting profile images from device gallery or camera.
abstract interface class ProfilePhotoPickerService {
  Future<PickedProfilePhoto?> pickFromGallery();
  Future<PickedProfilePhoto?> pickFromCamera();
}

/// Platform `image_picker` implementation for selecting profile photos.
final class DefaultProfilePhotoPickerService
    implements ProfilePhotoPickerService {
  DefaultProfilePhotoPickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedProfilePhoto?> pickFromGallery() =>
      _pickImage(ImageSource.gallery);

  @override
  Future<PickedProfilePhoto?> pickFromCamera() =>
      _pickImage(ImageSource.camera);

  Future<PickedProfilePhoto?> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) return null;
    final lowerName = picked.name.toLowerCase();
    final mimeType = lowerName.endsWith('.png')
        ? 'image/png'
        : lowerName.endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';
    return PickedProfilePhoto(
      bytes: bytes,
      filename: picked.name.isNotEmpty ? picked.name : 'profile_photo.jpg',
      mimeType: mimeType,
    );
  }
}

/// Uploads a picked profile photo to `/api/profile/photo`, falling back to a data URI offline.
Future<Result<String>> uploadOrEncodeProfilePhoto({
  required PickedProfilePhoto photo,
  ApiClient? apiClient,
}) async {
  if (photo.bytes.length > 750 * 1024) {
    return const ResultError(
      ValidationFailure('Profile photo must be smaller than 750 KB.'),
    );
  }
  if (apiClient == null) {
    return Success(photo.toDataUrl());
  }
  final response = await apiClient.post(
    ApiEndpoints.profilePhoto,
    body: {
      'photoBase64': photo.toDataUrl(),
      'filename': photo.filename,
    },
  );
  return response.fold(
    onFailure: ResultError.new,
    onSuccess: (envelope) {
      final data = extractApiMap(envelope);
      final url =
          (data['profilePhotoUrl'] ?? data['profile_photo_url'] ?? '')
              as String;
      if (url.trim().isEmpty) {
        return const ResultError(
          ServerFailure('Server did not return a profile photo URL.'),
        );
      }
      return Success(url.trim());
    },
  );
}
