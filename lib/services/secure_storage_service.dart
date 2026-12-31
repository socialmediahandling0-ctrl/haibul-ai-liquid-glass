import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bridge to Android Keystore (AES-256-GCM) encrypted storage via native MethodChannel.
/// Never hardcodes encryption keys inside Dart or APK assets.
/// On Web or unsupported test hosts, falls back honestly to volatile in-memory storage.
class SecureStorageService {
  static const MethodChannel _channel =
      MethodChannel('com.haibul.haibul_ai/security');

  final Map<String, String> _memoryFallback = {};
  bool _nativeAvailable = !kIsWeb;

  bool get isHardwareBackedPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android && _nativeAvailable;

  Future<void> write(String key, String value) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _channel.invokeMethod<void>('write', {'key': key, 'value': value});
        return;
      } on MissingPluginException {
        _nativeAvailable = false;
      } on PlatformException {
        // Fall through to volatile memory only when Keystore rejects write.
      }
    }
    _memoryFallback[key] = value;
  }

  Future<String?> read(String key) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        return await _channel.invokeMethod<String>('read', {'key': key});
      } on MissingPluginException {
        _nativeAvailable = false;
      } on PlatformException {
        return _memoryFallback[key];
      }
    }
    return _memoryFallback[key];
  }

  Future<void> delete(String key) async {
    _memoryFallback.remove(key);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _channel.invokeMethod<void>('delete', {'key': key});
      } on MissingPluginException {
        _nativeAvailable = false;
      } on PlatformException {
        // Ignore missing alias deletion errors cleanly.
      }
    }
  }

  Future<void> clearAll() async {
    _memoryFallback.clear();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _channel.invokeMethod<void>('clear');
      } on MissingPluginException {
        _nativeAvailable = false;
      } on PlatformException {
        // Safe cleanup fallback.
      }
    }
  }
}
