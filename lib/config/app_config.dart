import 'package:flutter/foundation.dart';

/// Build-time configuration, passed with `--dart-define-from-file=env.json`.
class AppConfig {
  const AppConfig({
    required this.iosApiKey,
    required this.androidApiKey,
    required this.entitlementId,
  });

  factory AppConfig.fromEnvironment() => const AppConfig(
    iosApiKey: String.fromEnvironment('REVENUECAT_IOS_KEY'),
    androidApiKey: String.fromEnvironment('REVENUECAT_ANDROID_KEY'),
    entitlementId: String.fromEnvironment('ENTITLEMENT_ID', defaultValue: 'premium'),
  );

  final String iosApiKey;
  final String androidApiKey;
  final String entitlementId;

  /// RevenueCat public key for the current platform, or null if not set.
  String? get apiKeyForCurrentPlatform {
    if (kIsWeb) return null;
    final key = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => iosApiKey,
      TargetPlatform.android => androidApiKey,
      _ => '',
    };
    return key.isEmpty ? null : key;
  }

  /// Without a key the app runs against an in-memory demo repository.
  bool get isDemoMode => apiKeyForCurrentPlatform == null;
}
