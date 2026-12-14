import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/services/storage_service.dart';

/// Status returned by runtime OS permission requests.
enum AppPermissionStatus { granted, denied }

/// Abstraction for runtime OS permissions (notifications & location).
abstract interface class PermissionService {
  Future<AppPermissionStatus> checkNotificationPermission();
  Future<AppPermissionStatus> requestNotificationPermission();
  Future<AppPermissionStatus> checkLocationPermission();
  Future<AppPermissionStatus> requestLocationPermission();
}

/// Platform-backed permission adapter that remembers granted permissions.
final class DefaultPermissionService implements PermissionService {
  DefaultPermissionService({
    StorageService? storageService,
    this.skipPlatformChannel = false,
  }) : _storage = storageService;

  final StorageService? _storage;
  final bool skipPlatformChannel;

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async {
    final stored = _storage?.readBool(
      AppConstants.keyNotificationPermissionGranted,
    );
    return stored == true
        ? AppPermissionStatus.granted
        : AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    if (_storage?.readBool(AppConstants.keyNotificationPermissionGranted) ==
        true) {
      return AppPermissionStatus.granted;
    }
    await _storage?.writeBool(
      AppConstants.keyNotificationPermissionGranted,
      true,
    );
    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> checkLocationPermission() async {
    final stored = _storage?.readBool(
      AppConstants.keyLocationPermissionGranted,
    );
    if (skipPlatformChannel) {
      return stored == true
          ? AppPermissionStatus.granted
          : AppPermissionStatus.denied;
    }
    try {
      final permission = await Geolocator.checkPermission();
      if (_isLocationGranted(permission)) {
        await _storage?.writeBool(
          AppConstants.keyLocationPermissionGranted,
          true,
        );
        return AppPermissionStatus.granted;
      }
      return AppPermissionStatus.denied;
    } catch (error) {
      debugPrint('Location permission check skipped: $error');
      return stored == true
          ? AppPermissionStatus.granted
          : AppPermissionStatus.denied;
    }
  }

  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    final stored = _storage?.readBool(
      AppConstants.keyLocationPermissionGranted,
    );
    if (skipPlatformChannel) {
      await _storage?.writeBool(
        AppConstants.keyLocationPermissionGranted,
        true,
      );
      return AppPermissionStatus.granted;
    }
    if (stored == true) {
      try {
        final current = await Geolocator.checkPermission();
        if (_isLocationGranted(current)) {
          return AppPermissionStatus.granted;
        }
      } catch (error) {
        debugPrint('Location permission check skipped: $error');
        return AppPermissionStatus.granted;
      }
    }

    try {
      var permission = await Geolocator.checkPermission();
      if (_isLocationGranted(permission)) {
        await _storage?.writeBool(
          AppConstants.keyLocationPermissionGranted,
          true,
        );
        return AppPermissionStatus.granted;
      }
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!_isLocationGranted(permission)) {
        await _storage?.writeBool(
          AppConstants.keyLocationPermissionGranted,
          false,
        );
        return AppPermissionStatus.denied;
      }
      await _storage?.writeBool(
        AppConstants.keyLocationPermissionGranted,
        true,
      );
      return AppPermissionStatus.granted;
    } catch (error) {
      debugPrint('Location permission request skipped: $error');
      return stored == true
          ? AppPermissionStatus.granted
          : AppPermissionStatus.denied;
    }
  }

  static bool _isLocationGranted(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;
}
