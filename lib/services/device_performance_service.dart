import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// Silent on-device hardware tier used purely for invisible performance tuning
/// (cache budgets, list pre-render distance, storage write coalescing).
/// Never alters the UI design, layout, colors, or features.
enum DevicePerformanceTier {
  lite, // <= 2.5 GB RAM, Android Go / isLowRamDevice, or <= 4 CPU cores
  balanced, // 3 - 4 GB RAM
  high, // 6 GB+ RAM
}

class DevicePerformanceProfile {
  const DevicePerformanceProfile({
    required this.tier,
    required this.totalRamMb,
    required this.isLowRamDevice,
    required this.cpuCores,
    required this.sdkInt,
    required this.imageCacheMaxCount,
    required this.imageCacheMaxBytes,
    required this.listCacheExtent,
    required this.storageDebounceMs,
  });

  final DevicePerformanceTier tier;
  final int totalRamMb;
  final bool isLowRamDevice;
  final int cpuCores;
  final int sdkInt;

  /// Flutter ImageCache count & byte caps tuned for the device's RAM.
  final int imageCacheMaxCount;
  final int imageCacheMaxBytes;

  /// Scrollable ListView/SliverList off-screen pre-render distance (logical px).
  final double listCacheExtent;

  /// Debounce window (ms) for coalescing rapid background SharedPreferences writes.
  final int storageDebounceMs;

  static const DevicePerformanceProfile defaultBalanced =
      DevicePerformanceProfile(
    tier: DevicePerformanceTier.balanced,
    totalRamMb: 4096,
    isLowRamDevice: false,
    cpuCores: 6,
    sdkInt: 33,
    imageCacheMaxCount: 60,
    imageCacheMaxBytes: 30 << 20, // 30 MB
    listCacheExtent: 250.0,
    storageDebounceMs: 350,
  );

  /// Pure classification helper (also used by unit tests).
  factory DevicePerformanceProfile.fromSpecs({
    required int totalRamMb,
    required bool isLowRamDevice,
    required int cpuCores,
    int sdkInt = 31,
  }) {
    if (isLowRamDevice || totalRamMb <= 2600 || cpuCores <= 4) {
      return DevicePerformanceProfile(
        tier: DevicePerformanceTier.lite,
        totalRamMb: totalRamMb,
        isLowRamDevice: isLowRamDevice,
        cpuCores: cpuCores,
        sdkInt: sdkInt,
        imageCacheMaxCount: 30,
        imageCacheMaxBytes: 15 << 20, // 15 MB
        listCacheExtent: 140.0,
        storageDebounceMs: 650,
      );
    }
    if (totalRamMb <= 4600) {
      return DevicePerformanceProfile(
        tier: DevicePerformanceTier.balanced,
        totalRamMb: totalRamMb,
        isLowRamDevice: isLowRamDevice,
        cpuCores: cpuCores,
        sdkInt: sdkInt,
        imageCacheMaxCount: 60,
        imageCacheMaxBytes: 30 << 20, // 30 MB
        listCacheExtent: 250.0,
        storageDebounceMs: 350,
      );
    }
    return DevicePerformanceProfile(
      tier: DevicePerformanceTier.high,
      totalRamMb: totalRamMb,
      isLowRamDevice: isLowRamDevice,
      cpuCores: cpuCores,
      sdkInt: sdkInt,
      imageCacheMaxCount: 120,
      imageCacheMaxBytes: 60 << 20, // 60 MB
      listCacheExtent: 400.0,
      storageDebounceMs: 200,
    );
  }
}

/// Silently inspects local hardware specs once at startup (Android MethodChannel,
/// zero permissions, 100% on-device) and tunes Flutter's internal cache budgets.
abstract final class DevicePerformanceService {
  static const MethodChannel _channel =
      MethodChannel('com.daisiesanddrills.bloom_lpt/home_widget');

  static DevicePerformanceProfile _profile =
      DevicePerformanceProfile.defaultBalanced;
  static bool _initialized = false;

  static DevicePerformanceProfile get profile => _profile;

  /// Detects device RAM/CPU silently and applies ImageCache caps immediately.
  static Future<DevicePerformanceProfile> initialize() async {
    if (_initialized) return _profile;
    _initialized = true;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final raw = await _channel.invokeMapMethod<String, dynamic>(
          'getDeviceSpecs',
        );
        if (raw != null) {
          final totalRamMb = (raw['totalRamMb'] as num?)?.toInt() ?? 4096;
          final isLowRam = raw['isLowRamDevice'] as bool? ?? false;
          final cpuCores = (raw['cpuCores'] as num?)?.toInt() ?? 6;
          final sdkInt = (raw['sdkInt'] as num?)?.toInt() ?? 31;
          _profile = DevicePerformanceProfile.fromSpecs(
            totalRamMb: totalRamMb,
            isLowRamDevice: isLowRam,
            cpuCores: cpuCores,
            sdkInt: sdkInt,
          );
        }
      } catch (_) {
        // Safe fallback on tests or unsupported hosts
        _profile = DevicePerformanceProfile.defaultBalanced;
      }
    }

    applyImageCacheBudget(_profile);
    return _profile;
  }

  /// Applies the tier's ImageCache limits so 2 GB RAM devices stay well below OOM.
  static void applyImageCacheBudget(DevicePerformanceProfile profile) {
    try {
      final cache = PaintingBinding.instance.imageCache;
      cache.maximumSize = profile.imageCacheMaxCount;
      cache.maximumSizeBytes = profile.imageCacheMaxBytes;
    } catch (_) {
      // Ignore if PaintingBinding is not initialized
    }
  }

  /// Called from WidgetsBindingObserver.didHaveMemoryPressure() when Android/iOS
  /// warns that system RAM is critically low (e.g., background apps on 2 GB RAM).
  static void handleMemoryPressure() {
    try {
      final cache = PaintingBinding.instance.imageCache;
      cache.clear();
      cache.clearLiveImages();
    } catch (_) {
      // Safe no-op
    }
  }
}
