import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'session_storage.dart';
import 'rebite_route_tracker.dart';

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
    final initial = (lockedRoute != null && lockedRoute.isNotEmpty && lockedRoute != '/')
        ? lockedRoute
        : AppRoutes.onboarding;

    return MaterialApp(
      title: 'ReBite — Food Rescue Platform',
      debugShowCheckedModeBanner: false,
      theme: appThemeData,
      initialRoute: initial,
      onGenerateRoute: onGenerateAppRoute,
      navigatorObservers: [RebiteRouteObserver()],
    );
  }
}
