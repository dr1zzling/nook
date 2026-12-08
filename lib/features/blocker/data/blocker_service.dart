import 'dart:io';

import 'package:flutter/services.dart';

class InstalledApp {
  const InstalledApp({required this.packageName, required this.label, this.icon});

  final String packageName;
  final String label;
  final Uint8List? icon;
}

class BlockerStatus {
  const BlockerStatus({
    required this.supported,
    required this.accessibilityEnabled,
    required this.blocking,
    this.batteryUnrestricted = false,
  });

  final bool supported;
  final bool accessibilityEnabled;
  final bool blocking;
  final bool batteryUnrestricted;

  static const unsupported = BlockerStatus(
    supported: false,
    accessibilityEnabled: false,
    blocking: false,
  );
}

/// Jembatan ke AppBlockerService (Kotlin).
class BlockerService {
  const BlockerService();

  static const _channel = MethodChannel('nook/blocker');

  bool get supported => Platform.isAndroid;

  Future<List<InstalledApp>> installedApps() async {
    if (!supported) return const [];
    try {
      final result = await _channel.invokeListMethod<Map<dynamic, dynamic>>('listApps');
      if (result == null) return const [];
      return result
          .map((m) => InstalledApp(
                packageName: m['packageName'] as String,
                label: m['label'] as String? ?? m['packageName'] as String,
                icon: m['icon'] as Uint8List?,
              ))
          .toList()
        ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    } on PlatformException {
      return const [];
    }
  }

  Future<BlockerStatus> status() async {
    if (!supported) return BlockerStatus.unsupported;
    try {
      final enabled = await _channel.invokeMethod<bool>('isAccessibilityEnabled') ?? false;
      final blocking = await _channel.invokeMethod<bool>('isBlocking') ?? false;
      final battery =
          await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations') ?? false;
      return BlockerStatus(
        supported: true,
        accessibilityEnabled: enabled,
        blocking: blocking,
        batteryUnrestricted: battery,
      );
    } on PlatformException {
      return BlockerStatus.unsupported;
    }
  }

  Future<void> openAccessibilitySettings() async {
    if (!supported) return;
    await _channel.invokeMethod<void>('openAccessibilitySettings');
  }

  Future<void> openBatteryOptimizationSettings() async {
    if (!supported) return;
    await _channel.invokeMethod<void>('openBatteryOptimizationSettings');
  }

  Future<void> setBlocked(List<String> packages) async {
    if (!supported) return;
    await _channel.invokeMethod<void>('setBlockedApps', {'packages': packages});
  }

  Future<void> setBlocking(bool enabled, {DateTime? until}) async {
    if (!supported) return;
    await _channel.invokeMethod<void>('setBlocking', {
      'enabled': enabled,
      'until': until?.millisecondsSinceEpoch,
    });
  }

  Future<void> setAllowlist(List<String> packages) async {
    if (!supported) return;
    await _channel.invokeMethod<void>('setAllowlist', {'packages': packages});
  }
}
