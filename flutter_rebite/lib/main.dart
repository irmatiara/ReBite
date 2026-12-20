
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'session_storage.dart';
import 'rebite_route_tracker.dart';
import 'rebite_onboarding.dart';
import 'rebite_restaurant_dashboard.dart';
import 'rebite_restaurant_profile.dart';
import 'form_post_surplus.dart';
import 'restaurant_sidejob.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionStorage.init();

  runApp(const RebiteApp());
}

class RebiteApp extends StatelessWidget {
  const RebiteApp({super.key});

  // Kembali ke Dashboard Restoran.
  void _goDashboard(BuildContext context) {
    Navigator.popUntil(
      context,
      ModalRoute.withName('/restaurant-dashboard'),
    );
  }

  // Membuka Post Surplus dari Dashboard.
  void _openPostSurplus(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormPostSurplus(
          onDashboard: () => _goDashboard(context),
          onSidejob: () => _openSidejobFromForm(context),
        ),
      ),
    );
  }

  // Membuka Sidejob dari Post Surplus.
  void _openSidejobFromForm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantSidejobPage(
          onDashboard: () => _goDashboard(context),

          // Kembali ke halaman Post Surplus sebelumnya.
          onPostSurplus: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  // Membuka Sidejob langsung dari Dashboard.
  void _openSidejobFromDashboard(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantSidejobPage(
          onDashboard: () => _goDashboard(context),

          // Membuka Post Surplus dari Sidejob.
          onPostSurplus: () {
            _openPostSurplusFromSidejob(context);
          },
        ),
      ),
    );
  }

  // Membuka Post Surplus dari Sidejob.
  void _openPostSurplusFromSidejob(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormPostSurplus(
          onDashboard: () => _goDashboard(context),

          // Kembali ke Sidejob sebelumnya.
          onSidejob: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReBite — Food Rescue Platform',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kBgLight,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kBrunswick,
          primary: kBrunswick,
          secondary: kTangerine,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),

      routes: {
        '/restaurant-dashboard': (context) =>
            RebiteRestaurantDashboard(
              onPostSurplus: () {
                _openPostSurplus(context);
              },

              onOpenProfile: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const RebiteRestaurantProfile(),
                  ),
                );
              },

              onOpenSidejob: () {
                _openSidejobFromDashboard(context);
              },
            ),
      },

      home: const RebiteOnboarding(),

      onGenerateRoute: onGenerateAppRoute,

      navigatorObservers: [
        RebiteRouteObserver(),
      ],
    );
  }
}
