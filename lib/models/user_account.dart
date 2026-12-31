import 'subscription_plan.dart';

/// Authenticated user profile returned by the server backend.
/// No fake local accounts are ever created.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.tier,
    required this.dailyUsage,
    required this.dailyLimit,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String displayName;
  final SubscriptionTier tier;
  final int dailyUsage;
  final int dailyLimit;
  final DateTime createdAt;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String? ?? 'User',
      tier: SubscriptionTier.fromKey(json['tier'] as String?),
      dailyUsage: (json['dailyUsage'] as num?)?.toInt() ?? 0,
      dailyLimit: (json['dailyLimit'] as num?)?.toInt() ?? 20,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class BackendHealth {
  const BackendHealth({
    required this.online,
    required this.aiProviderConfigured,
    required this.googleSignInConfigured,
    required this.playBillingConfigured,
    required this.playIntegrityConfigured,
    this.errorMessage,
  });

  final bool online;
  final bool aiProviderConfigured;
  final bool googleSignInConfigured;
  final bool playBillingConfigured;
  final bool playIntegrityConfigured;
  final String? errorMessage;

  static const BackendHealth disconnected = BackendHealth(
    online: false,
    aiProviderConfigured: false,
    googleSignInConfigured: false,
    playBillingConfigured: false,
    playIntegrityConfigured: false,
  );
}
