import 'package:flutter/material.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'features/subscription/data/mock_purchases_repository.dart';
import 'features/subscription/data/purchases_repository.dart';
import 'features/subscription/data/revenuecat_purchases_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  final repository = await _createRepository(config);
  runApp(App(repository: repository, isDemoMode: config.isDemoMode));
}

Future<PurchasesRepository> _createRepository(AppConfig config) async {
  final apiKey = config.apiKeyForCurrentPlatform;
  if (apiKey == null) return MockPurchasesRepository();

  await RevenueCatPurchasesRepository.configure(apiKey);
  return RevenueCatPurchasesRepository(entitlementId: config.entitlementId);
}
