import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/onboarding/presentation/providers/onboarding_provider.dart';
import 'injection_container.dart';

/// Root widget: provides state to the tree and hosts the router.
class ServeNearApp extends StatelessWidget {
  const ServeNearApp({super.key, required this.container});

  final InjectionContainer container;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: container.providers(),
      child: const _RouterHost(),
    );
  }
}

class _RouterHost extends StatefulWidget {
  const _RouterHost();

  @override
  State<_RouterHost> createState() => _RouterHostState();
}

class _RouterHostState extends State<_RouterHost> {
  late final GoRouter _router = createRouter(
    context.read<AuthProvider>(),
    context.read<OnboardingProvider>(),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
      // Respect the user's font size setting, but cap it so layouts stay
      // usable on small phones with "huge" text.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: child!,
      ),
    );
  }
}
