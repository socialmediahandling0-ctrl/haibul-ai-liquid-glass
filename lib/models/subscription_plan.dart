import '../config/app_config.dart';

enum SubscriptionTier {
  free,
  pro,
  premium;

  String get label => switch (this) {
        SubscriptionTier.free => 'FREE',
        SubscriptionTier.pro => 'PRO',
        SubscriptionTier.premium => 'PREMIUM',
      };

  static SubscriptionTier fromKey(String? key) => switch (key?.toLowerCase()) {
        'pro' => SubscriptionTier.pro,
        'premium' => SubscriptionTier.premium,
        _ => SubscriptionTier.free,
      };
}

enum BillingPeriod {
  monthly,
  yearly;

  String get label => switch (this) {
        BillingPeriod.monthly => 'Monthly',
        BillingPeriod.yearly => 'Yearly',
      };
}

class SubscriptionPlanSpec {
  const SubscriptionPlanSpec({
    required this.tier,
    required this.headline,
    required this.summary,
    required this.benefits,
    this.monthlyProductId,
    this.yearlyProductId,
  });

  final SubscriptionTier tier;
  final String headline;
  final String summary;
  final List<String> benefits;
  final String? monthlyProductId;
  final String? yearlyProductId;

  String? productIdFor(BillingPeriod period) => switch (period) {
        BillingPeriod.monthly => monthlyProductId,
        BillingPeriod.yearly => yearlyProductId,
      };

  static List<SubscriptionPlanSpec> get catalog => const [
        SubscriptionPlanSpec(
          tier: SubscriptionTier.free,
          headline: 'Starter Universe',
          summary: 'Essential AI assistant access with basic daily limits.',
          benefits: [
            'Limited daily AI usage (server-enforced)',
            'Access to all 4 assistant personalities',
            'Basic conversation history',
            'Local voice preview & Liquid Glass UI',
          ],
        ),
        SubscriptionPlanSpec(
          tier: SubscriptionTier.pro,
          headline: 'Expanded Intelligence',
          summary: 'Built for daily workflows, writing, and voice power users.',
          monthlyProductId: AppConfig.proMonthlyProductId,
          yearlyProductId: AppConfig.proYearlyProductId,
          benefits: [
            'Higher daily usage quota',
            'Advanced AI models where configured',
            'Extended conversation history',
            'Additional voice & language options',
          ],
        ),
        SubscriptionPlanSpec(
          tier: SubscriptionTier.premium,
          headline: 'Full AI Operating System',
          summary: 'Maximum configured capacity and priority routing.',
          monthlyProductId: AppConfig.premiumMonthlyProductId,
          yearlyProductId: AppConfig.premiumYearlyProductId,
          benefits: [
            'Highest configured usage limits',
            'Priority processing where available',
            'Advanced assistant workflows',
            'Premium Liquid Glass customization',
          ],
        ),
      ];
}

/// Server-verified entitlement snapshot. Never unlocked via client boolean alone.
class EntitlementSnapshot {
  const EntitlementSnapshot({
    required this.tier,
    required this.dailyUsage,
    required this.dailyLimit,
    required this.playBillingConfigured,
    this.verifiedByServer = false,
  });

  final SubscriptionTier tier;
  final int dailyUsage;
  final int dailyLimit;
  final bool playBillingConfigured;
  final bool verifiedByServer;

  static const EntitlementSnapshot unverifiedFree = EntitlementSnapshot(
    tier: SubscriptionTier.free,
    dailyUsage: 0,
    dailyLimit: 0,
    playBillingConfigured: false,
    verifiedByServer: false,
  );
}
