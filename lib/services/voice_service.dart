import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum VoicePermissionState {
  unknown,
  granted,
  denied,
  unavailable,
}

class VoiceEvent {
  const VoiceEvent({
    required this.type,
    this.text,
    this.rmsDb,
    this.error,
  });

  final String type; // partial | final | rms | state | error
  final String? text;
  final double? rmsDb;
  final String? error;
}

/// Real Android native SpeechRecognizer + TextToSpeech + RECORD_AUDIO permission bridge.
/// Never simulates speech recognition when unavailable.
class VoiceService {
  VoiceService();

  static const MethodChannel _channel =
      MethodChannel('com.haibul.haibul_ai/voice');

  final StreamController<VoiceEvent> _events =
      StreamController<VoiceEvent>.broadcast();

  Stream<VoiceEvent> get events => _events.stream;

  bool get _supportsNativeChannel =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool _channelPresent = true;
  bool _handlerAttached = false;
  bool get isSupported => _supportsNativeChannel && _channelPresent;

  void _ensureHandler() {
    if (_handlerAttached || !_supportsNativeChannel) return;
    try {
      _channel.setMethodCallHandler(_handleNativeCall);
      _handlerAttached = true;
    } catch (_) {
      _channelPresent = false;
    }
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    final args = (call.arguments as Map?)?.cast<String, dynamic>() ?? const {};
    switch (call.method) {
      case 'onPartialResult':
        _events.add(VoiceEvent(type: 'partial', text: args['text'] as String?));
      case 'onFinalResult':
        _events.add(VoiceEvent(type: 'final', text: args['text'] as String?));
      case 'onRmsChanged':
        _events.add(VoiceEvent(
          type: 'rms',
          rmsDb: (args['rms'] as num?)?.toDouble() ?? 0.0,
        ));
      case 'onError':
        _events.add(VoiceEvent(
          type: 'error',
          error: args['message'] as String? ?? 'Speech recognition error.',
        ));
      case 'onState':
        _events.add(VoiceEvent(type: 'state', text: args['state'] as String?));
    }
  }

  Future<VoicePermissionState> checkMicrophonePermission() async {
    if (!_supportsNativeChannel) return VoicePermissionState.unavailable;
    try {
      final granted = await _channel.invokeMethod<bool>('checkPermission');
      return granted == true
          ? VoicePermissionState.granted
          : VoicePermissionState.denied;
    } on MissingPluginException {
      _channelPresent = false;
      return VoicePermissionState.unavailable;
    } on PlatformException {
      return VoicePermissionState.unavailable;
    }
  }

  Future<VoicePermissionState> requestMicrophonePermission() async {
    if (!_supportsNativeChannel) return VoicePermissionState.unavailable;
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      return granted == true
          ? VoicePermissionState.granted
          : VoicePermissionState.denied;
    } on MissingPluginException {
      _channelPresent = false;
      return VoicePermissionState.unavailable;
    } on PlatformException {
      return VoicePermissionState.denied;
    }
  }

  Future<bool> startListening({String locale = 'en-US'}) async {
    if (!_supportsNativeChannel) return false;
    _ensureHandler();
    try {
      final started = await _channel.invokeMethod<bool>(
        'startListening',
        {'locale': locale},
      );
      return started == true;
    } on MissingPluginException {
      _channelPresent = false;
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> stopListening() async {
    if (!_supportsNativeChannel || !_channelPresent) return;
    try {
      await _channel.invokeMethod<void>('stopListening');
    } on PlatformException {
      // Ignore if recognizer is already stopped.
    }
  }

  Future<bool> speak(String text, {String locale = 'en-US', String? voiceName}) async {
    if (!_supportsNativeChannel || text.trim().isEmpty) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('speak', {
        'text': text.trim(),
        'locale': locale,
        'voiceName': voiceName,
      });
      return ok == true;
    } on MissingPluginException {
      _channelPresent = false;
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> stopSpeaking() async {
    if (!_supportsNativeChannel || !_channelPresent) return;
    try {
      await _channel.invokeMethod<void>('stopSpeaking');
    } on PlatformException {
      // Ignore cleanly.
    }
  }

  Future<List<String>> getAvailableVoices() async {
    if (!_supportsNativeChannel) return const [];
    try {
      final list = await _channel.invokeMethod<List<dynamic>>('getVoices');
      return list?.map((e) => e.toString()).toList(growable: false) ?? const [];
    } on MissingPluginException {
      _channelPresent = false;
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  void dispose() {
    if (_handlerAttached && _supportsNativeChannel) {
      _channel.setMethodCallHandler(null);
    }
    _events.close();
  }
}
