import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/services/studio_media_picker_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/repository/merchant_staff_services_repository_impl.dart';

class _StaffUploadApi implements ApiClient {
  final calls = <(String, Map<String, dynamic>)>[];
  bool failUpload = false;

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    final data = body ?? <String, dynamic>{};
    calls.add((path, data));
    if (path == ApiEndpoints.registrationMedia) {
      if (failUpload) return const ResultError(ServerFailure('Upload failed'));
      return Success({
        'data': {'mediaUrl': 'media_${calls.length}'},
      });
    }
    return Success({
      'data': {'id': 'staff_1', ...data},
    });
  }

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) => throw UnimplementedError();

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) => throw UnimplementedError();
}

void main() {
  final image = PickedStudioMedia(
    bytes: Uint8List.fromList([1, 2, 3]),
    filename: 'photo.jpg',
    mimeType: 'image/jpeg',
  );

  test('uploads both images before saving staff details', () async {
    final api = _StaffUploadApi();
    final result = await MerchantStaffServicesRepositoryImpl(apiClient: api)
        .addStaff(
          name: 'Asha',
          specialty: 'Styling',
          experienceYears: 3,
          shiftLabel: 'Day',
          isIdVerified: true,
          isSelfieVerified: true,
          govIdType: 'Passport',
          govIdNumber: 'ABC123',
          photo: image,
          govIdDocument: image,
        );
    expect(result.isSuccess, isTrue);
    expect(api.calls.map((call) => call.$1), [
      ApiEndpoints.registrationMedia,
      ApiEndpoints.registrationMedia,
      ApiEndpoints.staff,
    ]);
    final body = api.calls.last.$2;
    expect(body['photoUrl'], 'media_1');
    expect(body['govIdDocUrl'], 'media_2');
    expect(body['govIdType'], 'Passport');
    expect(body['govIdNumber'], 'ABC123');
  });

  test('does not save staff when an upload fails', () async {
    final api = _StaffUploadApi()..failUpload = true;
    final result = await MerchantStaffServicesRepositoryImpl(apiClient: api)
        .addStaff(
          name: 'Asha',
          specialty: 'Styling',
          experienceYears: 3,
          shiftLabel: 'Day',
          isIdVerified: true,
          isSelfieVerified: true,
          photo: image,
          govIdDocument: image,
        );
    expect(result.isFailure, isTrue);
    expect(api.calls, hasLength(1));
  });
}
