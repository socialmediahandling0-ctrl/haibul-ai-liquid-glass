import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../models/assistant_profile.dart';
import '../models/chat_message.dart';
import '../models/orb_state.dart';

/// Shared application state for navigation, orb visual mode, preferences,
/// and local session drafts (with no fabricated AI responses).
class HaibulAppState extends ChangeNotifier {
  int _tabIndex = 0;
  OrbState _orbState = OrbState.idle;
  bool _performanceMode = false;
  bool _hapticsEnabled = true;
  bool _ambientGlow = true;
  bool _voiceWavePreview = true;
  int _entryCounter = 0;

  final List<ChatEntry> _entries = [];

  int get tabIndex => _tabIndex;
  OrbState get orbState => _orbState;
  bool get performanceMode => _performanceMode;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get ambientGlow => _ambientGlow;
  bool get voiceWavePreview => _voiceWavePreview;

  /// Effective blur sigma for Liquid Glass surfaces, scaled down in performance mode.
  double get glassBlurSigma => _performanceMode ? 6.0 : 16.0;

  List<ChatEntry> get allEntries => List.unmodifiable(_entries);

  List<ChatEntry> entriesFor(AssistantId id) =>
      _entries.where((e) => e.assistantId == id).toList(growable: false);

  List<ChatEntry> get userDraftEntries => _entries
      .where((e) => e.kind == MessageKind.userDraft)
      .toList(growable: false);

  void setTab(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void setOrbState(OrbState state) {
    if (_orbState == state) return;
    _orbState = state;
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void cycleOrbState() {
    _orbState = _orbState.next;
    _triggerHaptic(light: false);
    notifyListeners();
  }

  void toggleListening() {
    _orbState =
        _orbState == OrbState.listening ? OrbState.idle : OrbState.listening;
    _triggerHaptic(light: false);
    notifyListeners();
  }

  void setPerformanceMode(bool value) {
    _performanceMode = value;
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    _hapticsEnabled = value;
    if (value) HapticFeedback.selectionClick();
    notifyListeners();
  }

  void setAmbientGlow(bool value) {
    _ambientGlow = value;
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void setVoiceWavePreview(bool value) {
    _voiceWavePreview = value;
    _triggerHaptic(light: true);
    notifyListeners();
  }

  /// Stores a real user draft locally and appends an honest system notice
  /// explaining that no live AI backend is connected.
  void addUserDraft(AssistantId assistantId, String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now();
    _entryCounter++;
    _entries.add(
      ChatEntry(
        id: 'draft_$_entryCounter',
        assistantId: assistantId,
        kind: MessageKind.userDraft,
        text: trimmed,
        timestamp: now,
      ),
    );
    _entryCounter++;
    _entries.add(
      ChatEntry(
        id: 'notice_$_entryCounter',
        assistantId: assistantId,
        kind: MessageKind.systemNotice,
        text:
            'Draft saved in local session history. Connect an AI backend endpoint in Settings to generate live responses.',
        timestamp: now,
      ),
    );
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void clearHistory() {
    if (_entries.isEmpty) return;
    _entries.clear();
    _triggerHaptic(light: false);
    notifyListeners();
  }

  void triggerImpact() => _triggerHaptic(light: true);

  void _triggerHaptic({required bool light}) {
    if (!_hapticsEnabled || kIsWeb) return;
    if (light) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.lightImpact();
    }
  }
}

/// InheritedNotifier scope to cleanly access [HaibulAppState] anywhere without external packages.
class HaibulScope extends InheritedNotifier<HaibulAppState> {
  const HaibulScope({
    super.key,
    required HaibulAppState state,
    required super.child,
  }) : super(notifier: state);

  static HaibulAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HaibulScope>();
    assert(scope != null, 'HaibulScope not found in widget tree.');
    return scope!.notifier!;
  }
}
