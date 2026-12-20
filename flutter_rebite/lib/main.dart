import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'rebite_onboarding.dart';
import 'rebite_partner_claimer_signup.dart';
import 'rebite_route_tracker.dart';
import 'session_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionStorage.init();
  runApp(const RebiteApp());
}

class RebiteApp extends StatelessWidget {
  const RebiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lockedRoute = RebiteRouteTracker.getLockedRoute();
    final initial =
        (lockedRoute != null && lockedRoute.isNotEmpty && lockedRoute != '/')
            ? lockedRoute
            : AppRoutes.onboarding;

    return RebiteMultiProviderScope(
      child: MaterialApp(
        title: 'ReBite — Food Rescue Platform',
        debugShowCheckedModeBanner: false,
        theme: appThemeData,
        initialRoute: initial,
        onGenerateRoute: onGenerateAppRoute,
        navigatorObservers: [RebiteRouteObserver()],
      ),
    );
  }
}

// ============================================================================
// MULTI-PROVIDER WRAPPER (Digunakan di RebiteApp & entry point mandiri)
// ============================================================================
class RebiteMultiProviderScope extends StatelessWidget {
  final Widget child;

  const RebiteMultiProviderScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<OnboardingProvider>(
          create: (_) => OnboardingProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider<SignupFormProvider>(
          create: (_) => SignupFormProvider(),
        ),
      ],
      child: child,
    );
  }
}
