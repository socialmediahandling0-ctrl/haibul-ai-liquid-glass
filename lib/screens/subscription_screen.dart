import 'package:material_ui/material_ui.dart';
import '../models/subscription_plan.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/space_background.dart';

/// Premium FREE / PRO / PREMIUM subscription showcase.
/// Never unlocks paid tiers locally or simulates Google Play purchases.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  BillingPeriod _period = BillingPeriod.monthly;

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    final entitlement = state.entitlement;

    return Scaffold(
      backgroundColor: HaibulColors.spaceBlack,
      body: SpaceBackground(
        accentTint: HaibulColors.violet,
        secondaryTint: HaibulColors.electricBlue,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
                children: [
                  Row(
                    children: [
                      GlassIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        tooltip: 'Back',
                        size: 40,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'HAIBUL AI Plans',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: HaibulColors.frostWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Honest Billing Status Banner
                  LiquidGlassContainer(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(15),
                    accentColor: HaibulColors.statusStandby,
                    secondaryAccent: HaibulColors.violet,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.verified_user_outlined,
                                size: 17, color: HaibulColors.statusStandby),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entitlement.verifiedByServer
                                    ? 'Server-Verified Tier: ${entitlement.tier.label}'
                                    : 'Play Billing Setup Required',
                                style: const TextStyle(
                                  fontSize: 13.8,
                                  fontWeight: FontWeight.w700,
                                  color: HaibulColors.frostWhite,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entitlement.playBillingConfigured
                              ? 'Entitlements are verified server-side via Google Play Developer API purchase tokens.'
                              : 'Purchases are never faked or unlocked locally. Configure Play Console subscription products and GOOGLE_PLAY_SERVICE_ACCOUNT_JSON on the backend to enable live Google Play Billing.',
                          style: const TextStyle(
                            fontSize: 12.2,
                            height: 1.42,
                            color: HaibulColors.mutedIce,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Monthly / Yearly toggle
                  Center(
                    child: Wrap(
                      spacing: 8,
                      children: BillingPeriod.values.map((p) {
                        final selected = _period == p;
                        return ChoiceChip(
                          label: Text(p.label),
                          selected: selected,
                          onSelected: (_) => setState(() => _period = p),
                          selectedColor:
                              HaibulColors.electricBlue.withValues(alpha: 0.36),
                          backgroundColor: Colors.white.withValues(alpha: 0.06),
                          side: BorderSide(
                            color: selected
                                ? HaibulColors.iceBlue.withValues(alpha: 0.6)
                                : Colors.white.withValues(alpha: 0.14),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  ...SubscriptionPlanSpec.catalog.map((plan) {
                    final isCurrent = entitlement.tier == plan.tier;
                    final accent = switch (plan.tier) {
                      SubscriptionTier.free => HaibulColors.cyan,
                      SubscriptionTier.pro => HaibulColors.electricBlue,
                      SubscriptionTier.premium => HaibulColors.violet,
                    };
                    final productId = plan.productIdFor(_period);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: LiquidGlassContainer(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(18),
                        accentColor: accent,
                        secondaryAccent: HaibulColors.violet,
                        borderWidth: plan.tier == SubscriptionTier.premium
                            ? 1.4
                            : 1.0,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  plan.tier.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.4,
                                    color: accent,
                                  ),
                                ),
                                const Spacer(),
                                if (isCurrent)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9, vertical: 3),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: accent.withValues(alpha: 0.24),
                                    ),
                                    child: const Text(
                                      'CURRENT',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: HaibulColors.frostWhite,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              plan.headline,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: HaibulColors.frostWhite,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              plan.summary,
                              style: const TextStyle(
                                fontSize: 13,
                                color: HaibulColors.mutedIce,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...plan.benefits.map(
                              (b) => Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded,
                                        size: 15, color: accent),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        b,
                                        style: const TextStyle(
                                          fontSize: 12.8,
                                          color: HaibulColors.frostWhite,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (productId != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                'Play Product ID: $productId',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: HaibulColors.dimIce,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: entitlement.playBillingConfigured
                                      ? () =>
                                          state.refreshProfileAndEntitlement()
                                      : null,
                                  child: Text(
                                    entitlement.playBillingConfigured
                                        ? 'Continue via Google Play'
                                        : 'Configure Play Billing to Subscribe',
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),

                  LiquidGlassContainer(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(15),
                    accentColor: HaibulColors.iceBlue,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Billing, Restore & Cancellation',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: HaibulColors.frostWhite,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Subscriptions renew automatically unless cancelled in Google Play Store → Payments & subscriptions. Grace periods and billing holds are tracked by server-side entitlement checks.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: HaibulColors.mutedIce,
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: state.isSignedIn
                              ? state.refreshProfileAndEntitlement
                              : null,
                          icon: const Icon(Icons.restore_rounded, size: 17),
                          label: const Text('Restore Server Entitlements'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
