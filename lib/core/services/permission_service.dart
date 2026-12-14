import 'package:geolocator/geolocator.dart';

/// Status returned by runtime OS permission requests.
enum AppPermissionStatus { granted, denied }

/// Abstraction for runtime OS permissions (notifications & location).
abstract interface class PermissionService {
  Future<AppPermissionStatus> requestNotificationPermission();
  Future<AppPermissionStatus> requestLocationPermission();
}

/// Platform-backed permission adapter.
final class DefaultPermissionService implements PermissionService {
  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return AppPermissionStatus.denied;
    }
    return AppPermissionStatus.granted;
  }
}
