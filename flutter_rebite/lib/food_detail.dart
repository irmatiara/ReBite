import 'app_theme.dart';
import 'rebite_route_tracker.dart';
import 'rebite_claimer_dashboard_map.dart';
import 'package:flutter/material.dart';

class FoodDetail extends StatelessWidget {
  final int? id;

  const FoodDetail({super.key, this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.push(context, RebiteRouteTracker.createPageRoute(const RebiteClaimerDashboardMap()));
            }
          },
        ),
        title: Text('Detail Makanan #${id ?? 1}'),
        backgroundColor: AppColors.brunswick,
        foregroundColor: AppColors.vanilla,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.restaurant_rounded, size: 64, color: AppColors.brunswick),
            const SizedBox(height: 16),
            Text(
              'Detail Makanan #${id ?? 1}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
