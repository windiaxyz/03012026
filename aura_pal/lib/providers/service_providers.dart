import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/services.dart';

/// Core service singletons.
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final imageMetricsServiceProvider = Provider<ImageMetricsService>((ref) {
  return ImageMetricsService();
});

final auraEngineProvider = Provider<AuraEngine>((ref) {
  return AuraEngine();
});

final palmEngineProvider = Provider<PalmEngine>((ref) {
  return PalmEngine();
});

final horoscopeEngineProvider = Provider<HoroscopeEngine>((ref) {
  return HoroscopeEngine();
});

final friendEngineProvider = Provider<FriendEngine>((ref) {
  return FriendEngine();
});

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

final cloudServiceProvider = Provider<CloudService>((ref) {
  return LocalCloudService();
});
