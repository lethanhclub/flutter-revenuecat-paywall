import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/home/home_page.dart';
import 'features/subscription/cubit/subscription_cubit.dart';
import 'features/subscription/data/purchases_repository.dart';

class App extends StatelessWidget {
  const App({super.key, required this.repository, required this.isDemoMode});

  final PurchasesRepository repository;
  final bool isDemoMode;

  @override
  Widget build(BuildContext context) {
    // Provided above MaterialApp so every screen shares one premium state.
    return BlocProvider(
      create: (_) => SubscriptionCubit(repository)..load(),
      child: MaterialApp(
        title: 'RevenueCat Paywall',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        home: HomePage(isDemoMode: isDemoMode),
      ),
    );
  }
}
