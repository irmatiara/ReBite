import 'app_theme.dart';
import 'rebite_route_tracker.dart';
import 'sidejob_missions.dart';
import 'package:flutter/material.dart';

class SidejobRegister extends StatelessWidget {
  const SidejobRegister({super.key});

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
              Navigator.push(context, RebiteRouteTracker.createPageRoute(const SidejobMissions()));
            }
          },
        ),
        title: const Text('Daftar Relawan Sidejob'),
        backgroundColor: AppColors.brunswick,
        foregroundColor: AppColors.vanilla,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.two_wheeler_rounded, size: 64, color: AppColors.tangerine),
            SizedBox(height: 16),
            Text(
              'Pendaftaran Relawan Kurir Sidejob',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
