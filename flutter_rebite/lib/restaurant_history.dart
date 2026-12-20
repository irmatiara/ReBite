import 'package:flutter/material.dart';

import 'app_theme.dart';

class RestaurantHistoryPage extends StatelessWidget {
  const RestaurantHistoryPage({super.key});

  static const List<_RestaurantHistoryEntry> _deliveries = [
    _RestaurantHistoryEntry(
      title: '20 Box Makanan Siap Saji Donasi',
      person: 'Diantar oleh Driver #R-402',
      detail: 'Tujuan: Posko Peduli Sesama, Medan Kota',
      time: 'Hari ini, 18:42',
    ),
    _RestaurantHistoryEntry(
      title: 'Sisa Sayuran & Kulit Buah Bersih',
      person: 'Diantar oleh Driver #R-216',
      detail: 'Tujuan: Peternak Mitra Tani',
      time: 'Kemarin, 16:15',
    ),
  ];

  static const List<_RestaurantHistoryEntry> _claims = [
    _RestaurantHistoryEntry(
      title: 'Paket Nasi & Lauk Surplus Harian',
      person: 'Diklaim oleh Claimer #C-104',
      detail: '12 porsi diambil dan diverifikasi dengan QR',
      time: 'Hari ini, 17:20',
    ),
    _RestaurantHistoryEntry(
      title: 'Roti & Pastry Sisa Hari Ini',
      person: 'Diklaim oleh Claimer #C-217',
      detail: '5 paket berhasil diambil',
      time: 'Kemarin, 19:05',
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
                      _buildSectionTitle(
                        icon: Icons.local_shipping_outlined,
                        title: 'Riwayat Pengantaran',
                      ),
                      for (final entry in _deliveries) ...[
                        _HistoryCard(entry: entry),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 18),
                      _buildSectionTitle(
                        icon: Icons.confirmation_num_outlined,
                        title: 'Riwayat Klaim',
                      ),
                      for (final entry in _claims) ...[
                        _HistoryCard(entry: entry),
                        const SizedBox(height: 10),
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
                  'Riwayat Aktivitas',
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

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.tangerine, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.darkBrown,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RestaurantHistoryEntry {
  const _RestaurantHistoryEntry({
    required this.title,
    required this.person,
    required this.detail,
    required this.time,
  });

  final String title;
  final String person;
  final String detail;
  final String time;
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry});

  final _RestaurantHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.title,
            style: const TextStyle(
              color: AppColors.darkBrown,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            entry.person,
            style: const TextStyle(
              color: AppColors.brunswick,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            entry.detail,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            entry.time,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
