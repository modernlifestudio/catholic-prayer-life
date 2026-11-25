import 'package:flutter/services.dart';

/// Screen brightness through the app's own native channel (no plugin).
/// Every call fails quietly: Sanctuary still works without dimming.
class ScreenBrightness {
  const ScreenBrightness._();

  static const MethodChannel _channel = MethodChannel('prayerlife/entitlement');

  static Future<double?> get() async {
    try {
      final double? v = await _channel.invokeMethod<double>('getBrightness');
      return v;
    } catch (_) {
      return null;
    }
  }

  static Future<void> set(double value) async {
    try {
      await _channel.invokeMethod<void>('setBrightness', <String, dynamic>{
        'value': value,
      });
    } catch (_) {}
  }
}
