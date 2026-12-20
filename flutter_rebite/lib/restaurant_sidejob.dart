import 'package:flutter/material.dart';

import 'app_theme.dart';

class RestaurantSidejobPage extends StatelessWidget {
  const RestaurantSidejobPage({super.key});

  static const List<_DeliveryAssignment> _assignments = [
    _DeliveryAssignment(
      driver: 'Driver #R-402',
      food: '20 Box Makanan Siap Saji Donasi',
      pickup: 'Restoran ReBite',
      destination: 'Posko Peduli Sesama, Medan Kota',
      status: 'Sedang diantar',
    ),
    _DeliveryAssignment(
      driver: 'Driver #R-118',
      food: 'Paket Nasi & Lauk Surplus Harian',
      pickup: 'Restoran ReBite',
      destination: 'Titik Donasi Jalan Pemuda',
      status: 'Menunggu penjemputan',
    ),
    _DeliveryAssignment(
      driver: 'Driver #R-216',
      food: 'Sisa Sayuran & Kulit Buah Bersih',
      pickup: 'Restoran ReBite',
      destination: 'Peternak Mitra Tani',
      status: 'Selesai',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      const Text(
                        'Pengemudi & Pengantaran',
                        style: TextStyle(
                          color: AppColors.darkBrown,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Pantau siapa yang membawa setiap surplus dan ke mana makanan dikirim.',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      for (final assignment in _assignments) ...[
                        _DeliveryCard(assignment: assignment),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: AppColors.brunswick,
      padding: const EdgeInsets.fromLTRB(12, 10, 20, 14),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MITRA RESTORAN',
                  style: TextStyle(
                    color: AppColors.vanilla,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Sidejob & Kurir',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryAssignment {
  const _DeliveryAssignment({
    required this.driver,
    required this.food,
    required this.pickup,
    required this.destination,
    required this.status,
  });

  final String driver;
  final String food;
  final String pickup;
  final String destination;
  final String status;
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.assignment});

  final _DeliveryAssignment assignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.vanillaSoft,
                child: Icon(
                  Icons.local_shipping_outlined,
                  color: AppColors.brunswick,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  assignment.driver,
                  style: const TextStyle(
                    color: AppColors.darkBrown,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _StatusChip(label: assignment.status),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            assignment.food,
            style: const TextStyle(
              color: AppColors.brunswick,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _LocationRow(icon: Icons.storefront_outlined, label: assignment.pickup),
          const SizedBox(height: 7),
          _LocationRow(
            icon: Icons.location_on_outlined,
            label: assignment.destination,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.vanillaSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.brunswick,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.tangerine),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
