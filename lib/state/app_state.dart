import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';
import '../models/assistant_profile.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';
import '../models/orb_state.dart';
import '../models/subscription_plan.dart';
import '../models/user_account.dart';
import '../services/api_client.dart';
import '../services/secure_storage_service.dart';
import '../services/voice_service.dart';

/// Shared application state powering navigation, AI Orb visuals, real voice
/// bridge, conversation management (rename/delete/restore), backend auth,
/// server-verified subscriptions, and secure token storage.
class HaibulAppState extends ChangeNotifier {
  HaibulAppState({
    HaibulApiClient? apiClient,
    SecureStorageService? secureStorage,
    VoiceService? voiceService,
  })  : apiClient = apiClient ?? HaibulApiClient(),
        secureStorage = secureStorage ?? SecureStorageService(),
        voiceService = voiceService ?? VoiceService() {
    _voiceSub = this.voiceService.events.listen(_onVoiceEvent);
  }

  static const _kAuthTokenKey = 'haibul_auth_token';
  static const _uuid = Uuid();

  final HaibulApiClient apiClient;
  final SecureStorageService secureStorage;
  final VoiceService voiceService;
  StreamSubscription<VoiceEvent>? _voiceSub;

  int _tabIndex = 0;
  OrbState _orbState = OrbState.idle;
  bool _performanceMode = false;
  bool _hapticsEnabled = true;
  bool _ambientGlow = true;
  bool _voiceWavePreview = true;

  // Voice settings
  String _voiceLocale = 'en-US';
  String? _selectedTtsVoice;
  bool _isMuted = false;
  bool _isSpeaking = false;
  String _liveTranscript = '';
  double _voiceRmsLevel = 0.0;
  VoicePermissionState _micPermission = VoicePermissionState.unknown;
  List<String> _availableVoices = const [];
  String? _voiceError;

  // Backend, auth & entitlement state (never faked)
  BackendHealth _backendHealth = BackendHealth.disconnected;
  UserProfile? _currentUser;
  String? _authToken;
  EntitlementSnapshot _entitlement = EntitlementSnapshot.unverifiedFree;
  bool _isAuthBusy = false;
  String? _authError;

  // Multi-conversation history supporting search, rename, delete & restore
  final List<ConversationThread> _conversations = [];
  final Map<AssistantId, String> _activeConversationIds = {};

  int get tabIndex => _tabIndex;
  OrbState get orbState => _orbState;
  bool get performanceMode => _performanceMode;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get ambientGlow => _ambientGlow;
  bool get voiceWavePreview => _voiceWavePreview;
  double get glassBlurSigma => _performanceMode ? 6.0 : 16.0;

  String get voiceLocale => _voiceLocale;
  String? get selectedTtsVoice => _selectedTtsVoice;
  bool get isMuted => _isMuted;
  bool get isSpeaking => _isSpeaking;
  String get liveTranscript => _liveTranscript;
  double get voiceRmsLevel => _voiceRmsLevel;
  VoicePermissionState get micPermission => _micPermission;
  List<String> get availableVoices => List.unmodifiable(_availableVoices);
  String? get voiceError => _voiceError;

  BackendHealth get backendHealth => _backendHealth;
  bool get hasBackendConfigured => apiClient.isConfigured;
  UserProfile? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null && _authToken != null;
  EntitlementSnapshot get entitlement => _entitlement;
  bool get isAuthBusy => _isAuthBusy;
  String? get authError => _authError;

  List<ConversationThread> get activeConversations => _conversations
      .where((c) => !c.archived)
      .toList(growable: false)
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<ConversationThread> get archivedConversations => _conversations
      .where((c) => c.archived)
      .toList(growable: false)
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<ChatEntry> get allEntries => _conversations
      .where((c) => !c.archived)
      .expand((c) => c.entries)
      .toList(growable: false);

  List<ChatEntry> get userDraftEntries => allEntries
      .where((e) => e.kind == MessageKind.userDraft)
      .toList(growable: false);

  ConversationThread? activeConversationFor(AssistantId id) {
    final activeId = _activeConversationIds[id];
    if (activeId == null) return null;
    for (final c in _conversations) {
      if (c.id == activeId && !c.archived) return c;
    }
    return null;
  }

  List<ChatEntry> entriesFor(AssistantId id) =>
      activeConversationFor(id)?.entries ?? const [];

  ConversationThread _ensureActiveConversation(
    AssistantId assistantId,
    String firstPrompt,
  ) {
    final existing = activeConversationFor(assistantId);
    if (existing != null) return existing;

    final shortTitle = firstPrompt.length > 42
        ? '${firstPrompt.substring(0, 42)}…'
        : firstPrompt;
    final thread = ConversationThread(
      id: _uuid.v4(),
      assistantId: assistantId,
      title: shortTitle,
      entries: const [],
      updatedAt: DateTime.now(),
    );
    _conversations.add(thread);
    _activeConversationIds[assistantId] = thread.id;
    return thread;
  }

  void openConversation(ConversationThread thread) {
    _activeConversationIds[thread.assistantId] = thread.id;
    notifyListeners();
  }

  void startNewConversation(AssistantId assistantId) {
    _activeConversationIds.remove(assistantId);
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void renameConversation(String conversationId, String newTitle) {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;
    _conversations[idx] = _conversations[idx].copyWith(title: trimmed);
    notifyListeners();
  }

  void archiveConversation(String conversationId) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;
    final target = _conversations[idx];
    _conversations[idx] = target.copyWith(archived: true);
    if (_activeConversationIds[target.assistantId] == conversationId) {
      _activeConversationIds.remove(target.assistantId);
    }
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void restoreConversation(String conversationId) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;
    _conversations[idx] = _conversations[idx].copyWith(archived: false);
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void deleteConversationPermanently(String conversationId) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;
    final target = _conversations[idx];
    _conversations.removeAt(idx);
    if (_activeConversationIds[target.assistantId] == conversationId) {
      _activeConversationIds.remove(target.assistantId);
    }
    _triggerHaptic(light: false);
    notifyListeners();
  }

  void clearHistory() {
    if (_conversations.isEmpty) return;
    _conversations.clear();
    _activeConversationIds.clear();
    _triggerHaptic(light: false);
    notifyListeners();
  }

  // Initialization (called once after app boot; safe offline)
  Future<void> initialize() async {
    _authToken = await secureStorage.read(_kAuthTokenKey);
    _micPermission = await voiceService.checkMicrophonePermission();
    _availableVoices = await voiceService.getAvailableVoices();
    if (apiClient.isConfigured) {
      await refreshBackendHealth();
      if (_authToken != null) {
        await refreshProfileAndEntitlement();
      }
    }
    notifyListeners();
  }

  Future<void> refreshBackendHealth() async {
    _backendHealth = await apiClient.checkHealth();
    notifyListeners();
  }

  Future<void> refreshProfileAndEntitlement() async {
    final token = _authToken;
    if (token == null || !apiClient.isConfigured) return;
    try {
      _currentUser = await apiClient.fetchProfile(token);
      _entitlement = await apiClient.fetchBillingStatus(token);
      _authError = null;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await signOut();
      }
      _authError = e.message;
    }
    notifyListeners();
  }

  // Navigation & Orb state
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

  Future<void> toggleListening() async {
    if (_orbState == OrbState.listening) {
      _orbState = OrbState.idle;
      _voiceRmsLevel = 0.0;
      _triggerHaptic(light: false);
      notifyListeners();
      await voiceService.stopListening();
      return;
    }

    _voiceError = null;
    _liveTranscript = '';
    _orbState = OrbState.listening;
    _triggerHaptic(light: false);
    notifyListeners();

    if (voiceService.isSupported) {
      final perm = await voiceService.requestMicrophonePermission();
      _micPermission = perm;
      if (perm == VoicePermissionState.granted) {
        final started = await voiceService.startListening(locale: _voiceLocale);
        if (!started) {
          _voiceError =
              'Speech recognizer is unavailable on this device. Showing visual wave mode only.';
        }
      } else if (perm == VoicePermissionState.denied) {
        _voiceError =
            'Microphone permission denied. Enable mic access in Android Settings for real speech-to-text.';
      }
      notifyListeners();
    }
  }

  void _onVoiceEvent(VoiceEvent event) {
    switch (event.type) {
      case 'partial':
        _liveTranscript = event.text ?? '';
        notifyListeners();
      case 'final':
        _liveTranscript = event.text ?? '';
        _orbState = OrbState.idle;
        _voiceRmsLevel = 0.0;
        notifyListeners();
      case 'rms':
        _voiceRmsLevel = ((event.rmsDb ?? 0.0) / 10.0).clamp(0.0, 1.0);
        notifyListeners();
      case 'error':
        _voiceError = event.error;
        _orbState = OrbState.idle;
        _voiceRmsLevel = 0.0;
        notifyListeners();
      case 'state':
        if (event.text == 'stopped' && _orbState == OrbState.listening) {
          _orbState = OrbState.idle;
          notifyListeners();
        }
    }
  }

  Future<void> speakText(String text) async {
    if (_isMuted) return;
    _isSpeaking = true;
    notifyListeners();
    final ok = await voiceService.speak(
      text,
      locale: _voiceLocale,
      voiceName: _selectedTtsVoice,
    );
    if (!ok) {
      _isSpeaking = false;
      _voiceError = 'Text-to-speech is only available on configured Android devices.';
      notifyListeners();
    }
  }

  Future<void> stopSpeaking() async {
    await voiceService.stopSpeaking();
    _isSpeaking = false;
    notifyListeners();
  }

  void setMuted(bool value) {
    _isMuted = value;
    if (value) unawaited(stopSpeaking());
    notifyListeners();
  }

  void setVoiceLocale(String locale) {
    _voiceLocale = locale;
    _triggerHaptic(light: true);
    notifyListeners();
  }

  void setSelectedTtsVoice(String? voiceName) {
    _selectedTtsVoice = voiceName;
    notifyListeners();
  }

  Future<void> refreshVoiceStatus() async {
    _micPermission = await voiceService.checkMicrophonePermission();
    _availableVoices = await voiceService.getAvailableVoices();
    notifyListeners();
  }

  Future<VoicePermissionState> requestMicPermission() async {
    _micPermission = await voiceService.requestMicrophonePermission();
    notifyListeners();
    return _micPermission;
  }

  // Preferences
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

  // Auth actions (real HTTPS backend only — zero fake logins)
  Future<bool> signInWithEmail(String email, String password) async {
    _isAuthBusy = true;
    _authError = null;
    notifyListeners();
    try {
      final result = await apiClient.login(email: email, password: password);
      _authToken = result.token;
      _currentUser = result.user;
      await secureStorage.write(_kAuthTokenKey, result.token);
      await refreshProfileAndEntitlement();
      return true;
    } on ApiException catch (e) {
      _authError = e.message;
      return false;
    } finally {
      _isAuthBusy = false;
      notifyListeners();
    }
  }

  Future<bool> registerWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    _isAuthBusy = true;
    _authError = null;
    notifyListeners();
    try {
      final result = await apiClient.register(
        email: email,
        password: password,
        displayName: displayName,
      );
      _authToken = result.token;
      _currentUser = result.user;
      await secureStorage.write(_kAuthTokenKey, result.token);
      await refreshProfileAndEntitlement();
      return true;
    } on ApiException catch (e) {
      _authError = e.message;
      return false;
    } finally {
      _isAuthBusy = false;
      notifyListeners();
    }
  }

  Future<String?> requestPasswordReset(String email) async {
    try {
      await apiClient.requestPasswordReset(email);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> updateProfileName(String newName) async {
    final token = _authToken;
    if (token == null) return 'Sign in required.';
    try {
      _currentUser = await apiClient.updateDisplayName(token, newName);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<void> signOut() async {
    final token = _authToken;
    if (token != null && apiClient.isConfigured) {
      await apiClient.logout(token);
    }
    _authToken = null;
    _currentUser = null;
    _entitlement = EntitlementSnapshot.unverifiedFree;
    await secureStorage.delete(_kAuthTokenKey);
    notifyListeners();
  }

  Future<String?> deleteAccount() async {
    final token = _authToken;
    if (token == null) return 'Sign in required.';
    try {
      await apiClient.deleteAccount(token);
      _authToken = null;
      _currentUser = null;
      _entitlement = EntitlementSnapshot.unverifiedFree;
      _conversations.clear();
      _activeConversationIds.clear();
      await secureStorage.clearAll();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// Sends a prompt to the real configured backend with SSE streaming.
  /// When no backend/session is connected, saves a real local draft and shows
  /// an honest system status notice (never fabricates fake AI replies).
  Future<void> sendMessage(AssistantId assistantId, String rawText) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return;

    final thread = _ensureActiveConversation(assistantId, trimmed);
    final now = DateTime.now();
    final userEntry = ChatEntry(
      id: _uuid.v4(),
      assistantId: assistantId,
      kind: MessageKind.userDraft,
      text: trimmed,
      timestamp: now,
    );

    _appendEntry(thread.id, userEntry);
    _triggerHaptic(light: true);

    if (!apiClient.isConfigured || _authToken == null) {
      final noticeText = !apiClient.isConfigured
          ? 'Draft saved in local session history. Connect an AI backend endpoint in Settings to generate live responses.'
          : 'Draft saved locally. Sign in to your account to send messages through the secure backend proxy.';
      _appendEntry(
        thread.id,
        ChatEntry(
          id: _uuid.v4(),
          assistantId: assistantId,
          kind: MessageKind.systemNotice,
          text: noticeText,
          timestamp: DateTime.now(),
        ),
      );
      return;
    }

    // Real streaming request via configured HTTPS backend
    _orbState = OrbState.thinking;
    final replyId = _uuid.v4();
    _appendEntry(
      thread.id,
      ChatEntry(
        id: replyId,
        assistantId: assistantId,
        kind: MessageKind.assistantReply,
        text: '',
        timestamp: DateTime.now(),
        isStreaming: true,
      ),
    );

    try {
      final historyPayload = _conversations
          .firstWhere((c) => c.id == thread.id)
          .entries
          .where((e) =>
              e.id != replyId &&
              (e.kind == MessageKind.userDraft ||
                  e.kind == MessageKind.assistantReply))
          .map((e) => {
                'role': e.kind == MessageKind.userDraft ? 'user' : 'assistant',
                'content': e.text,
              })
          .toList();

      final buffer = StringBuffer();
      await for (final delta in apiClient.streamChat(
        token: _authToken!,
        assistantId: assistantId,
        messages: historyPayload,
      )) {
        buffer.write(delta);
        _updateEntry(
          thread.id,
          replyId,
          text: buffer.toString(),
          isStreaming: true,
        );
      }
      _updateEntry(
        thread.id,
        replyId,
        text: buffer.toString(),
        isStreaming: false,
      );
      await refreshProfileAndEntitlement();
    } on ApiException catch (e) {
      _removeEntry(thread.id, replyId);
      _appendEntry(
        thread.id,
        ChatEntry(
          id: _uuid.v4(),
          assistantId: assistantId,
          kind: MessageKind.systemNotice,
          text: 'Backend response unavailable: ${e.message}',
          timestamp: DateTime.now(),
        ),
      );
    } catch (_) {
      _removeEntry(thread.id, replyId);
      _appendEntry(
        thread.id,
        ChatEntry(
          id: _uuid.v4(),
          assistantId: assistantId,
          kind: MessageKind.systemNotice,
          text: 'Network error while reaching the AI backend proxy.',
          timestamp: DateTime.now(),
        ),
      );
    } finally {
      _orbState = OrbState.idle;
      notifyListeners();
    }
  }

  /// Preserved synchronous helper for existing local draft flows and tests.
  void addUserDraft(AssistantId assistantId, String rawText) {
    unawaited(sendMessage(assistantId, rawText));
  }

  void _appendEntry(String threadId, ChatEntry entry) {
    final idx = _conversations.indexWhere((c) => c.id == threadId);
    if (idx == -1) return;
    final current = _conversations[idx];
    _conversations[idx] = current.copyWith(
      entries: [...current.entries, entry],
      updatedAt: entry.timestamp,
    );
    notifyListeners();
  }

  void _updateEntry(
    String threadId,
    String entryId, {
    required String text,
    required bool isStreaming,
  }) {
    final idx = _conversations.indexWhere((c) => c.id == threadId);
    if (idx == -1) return;
    final current = _conversations[idx];
    final updated = current.entries
        .map((e) => e.id == entryId
            ? e.copyWith(text: text, isStreaming: isStreaming)
            : e)
        .toList(growable: false);
    _conversations[idx] = current.copyWith(
      entries: updated,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void _removeEntry(String threadId, String entryId) {
    final idx = _conversations.indexWhere((c) => c.id == threadId);
    if (idx == -1) return;
    final current = _conversations[idx];
    _conversations[idx] = current.copyWith(
      entries: current.entries.where((e) => e.id != entryId).toList(growable: false),
    );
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

  @override
  void dispose() {
    _voiceSub?.cancel();
    voiceService.dispose();
    apiClient.dispose();
    super.dispose();
  }
}

/// InheritedNotifier scope to cleanly access [HaibulAppState] across the widget tree.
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
