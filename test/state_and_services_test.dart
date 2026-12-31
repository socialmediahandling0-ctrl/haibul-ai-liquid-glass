import 'package:flutter_test/flutter_test.dart';
import 'package:haibul_ai/config/app_config.dart';
import 'package:haibul_ai/models/assistant_profile.dart';
import 'package:haibul_ai/models/chat_message.dart';
import 'package:haibul_ai/models/subscription_plan.dart';
import 'package:haibul_ai/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppConfig security validation', () {
    test('enforces HTTPS outside localhost development', () {
      expect(AppConfig.isSecureEndpoint('https://api.haibul.ai'), isTrue);
      expect(AppConfig.isSecureEndpoint('http://localhost:8787'), isTrue);
      expect(AppConfig.isSecureEndpoint('http://127.0.0.1:8787'), isTrue);
      expect(AppConfig.isSecureEndpoint('http://api.haibul.ai'), isFalse);
      expect(AppConfig.isSecureEndpoint('not-a-url'), isFalse);
    });

    test('default build exposes configurable Play product IDs and no backend secret', () {
      expect(AppConfig.apiBaseUrl, isEmpty);
      expect(AppConfig.proMonthlyProductId, 'haibul_pro_monthly');
      expect(AppConfig.proYearlyProductId, 'haibul_pro_yearly');
      expect(AppConfig.premiumMonthlyProductId, 'haibul_premium_monthly');
      expect(AppConfig.premiumYearlyProductId, 'haibul_premium_yearly');
    });
  });

  group('HaibulAppState conversation management & honest defaults', () {
    test('supports create, rename, archive, restore, and permanent delete', () async {
      final state = HaibulAppState();
      addTearDown(state.dispose);

      await state.sendMessage(AssistantId.maya, 'Plan my sprint goals');
      expect(state.activeConversations.length, 1);
      final thread = state.activeConversations.first;
      expect(
        thread.entries.where((e) => e.kind == MessageKind.assistantReply),
        isEmpty,
      );
      expect(
        thread.entries.where((e) => e.kind == MessageKind.systemNotice).length,
        1,
      );

      state.renameConversation(thread.id, 'Q1 Sprint Plan');
      expect(state.activeConversations.first.title, 'Q1 Sprint Plan');

      state.archiveConversation(thread.id);
      expect(state.activeConversations, isEmpty);
      expect(state.archivedConversations.length, 1);

      state.restoreConversation(thread.id);
      expect(state.activeConversations.length, 1);

      state.deleteConversationPermanently(thread.id);
      expect(state.activeConversations, isEmpty);
      expect(state.archivedConversations, isEmpty);
    });

    test('never unlocks paid subscription tiers locally without server verification', () {
      final state = HaibulAppState();
      addTearDown(state.dispose);
      expect(state.entitlement.tier, SubscriptionTier.free);
      expect(state.entitlement.verifiedByServer, isFalse);
      expect(state.isSignedIn, isFalse);
    });
  });
}
