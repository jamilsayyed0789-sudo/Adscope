import '../domain/profile_models.dart';

/// Interface for checking and requesting Android runtime & background permissions.
abstract interface class DevicePermissionService {
  Future<Map<DevicePermissionKind, bool>> checkAll();
  Future<bool> toggleOrRequest(DevicePermissionKind kind);
}

/// Safe stub that never assumes permissions are granted automatically.
class StubDevicePermissionService implements DevicePermissionService {
  final Map<DevicePermissionKind, bool> _states = {
    DevicePermissionKind.sms: false,
    DevicePermissionKind.phoneCallState: false,
    DevicePermissionKind.contacts: false,
    DevicePermissionKind.notifications: false,
    DevicePermissionKind.backgroundActivity: false,
  };

  @override
  Future<Map<DevicePermissionKind, bool>> checkAll() async {
    return Map<DevicePermissionKind, bool>.unmodifiable(_states);
  }

  @override
  Future<bool> toggleOrRequest(DevicePermissionKind kind) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final next = !(_states[kind] ?? false);
    _states[kind] = next;
    return next;
  }
}
