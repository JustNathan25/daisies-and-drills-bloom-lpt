import 'package:bloom_lpt/services/device_performance_service.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('DevicePerformanceProfile silently classifies 2GB, 4GB, and 8GB phones', () {
    // 2 GB budget Android phone -> Lite tier
    final lite2gb = DevicePerformanceProfile.fromSpecs(
      totalRamMb: 2048,
      isLowRamDevice: false,
      cpuCores: 8,
    );
    expect(lite2gb.tier, DevicePerformanceTier.lite);
    expect(lite2gb.imageCacheMaxBytes, 15 << 20);
    expect(lite2gb.imageCacheMaxCount, 30);
    expect(lite2gb.listCacheExtent, 140.0);

    // Android Go flag -> Lite tier even if RAM reads higher
    final androidGo = DevicePerformanceProfile.fromSpecs(
      totalRamMb: 3072,
      isLowRamDevice: true,
      cpuCores: 8,
    );
    expect(androidGo.tier, DevicePerformanceTier.lite);

    // 4 GB mid-range phone -> Balanced tier
    final mid4gb = DevicePerformanceProfile.fromSpecs(
      totalRamMb: 4096,
      isLowRamDevice: false,
      cpuCores: 8,
    );
    expect(mid4gb.tier, DevicePerformanceTier.balanced);
    expect(mid4gb.imageCacheMaxBytes, 30 << 20);

    // 8 GB flagship phone -> High tier
    final high8gb = DevicePerformanceProfile.fromSpecs(
      totalRamMb: 8192,
      isLowRamDevice: false,
      cpuCores: 8,
    );
    expect(high8gb.tier, DevicePerformanceTier.high);
    expect(high8gb.imageCacheMaxBytes, 60 << 20);
  });

  test('ImageCache budget and memory pressure handler operate safely', () {
    final lite = DevicePerformanceProfile.fromSpecs(
      totalRamMb: 2048,
      isLowRamDevice: true,
      cpuCores: 4,
    );
    DevicePerformanceService.applyImageCacheBudget(lite);
    expect(PaintingBinding.instance.imageCache.maximumSize, 30);
    expect(PaintingBinding.instance.imageCache.maximumSizeBytes, 15 << 20);

    // Memory pressure cleanup + runtime cache trim must not throw or lose state
    DevicePerformanceService.handleMemoryPressure();
    final state = BloomAppState();
    final beforeCount = state.allQuestions.length;
    state.trimRuntimeCaches();
    expect(state.allQuestions.length, beforeCount);
    state.dispose();
  });
}
