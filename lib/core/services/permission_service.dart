/// Status returned by runtime permission requests.
enum AppPermissionStatus { granted, denied }

/// Abstraction for runtime OS permissions (notifications & location).
abstract interface class PermissionService {
  Future<AppPermissionStatus> requestNotificationPermission();
  Future<AppPermissionStatus> requestLocationPermission();
}

/// Default permission adapter ready to be backed by `permission_handler`.
final class DefaultPermissionService implements PermissionService {
  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    return AppPermissionStatus.granted;
  }

  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    return AppPermissionStatus.granted;
  }
}
