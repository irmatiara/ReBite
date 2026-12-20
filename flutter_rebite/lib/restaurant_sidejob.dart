
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _green = Color(0xFF2C5745);
const Color _darkGreen = Color(0xFF1E3F32);
const Color _orange = Color(0xFFEB7D00);
const Color _cream = Color(0xFFEBE3A7);
const Color _bg = Color(0xFFF7F5EB);
const Color _brown = Color(0xFF2E2910);
const Color _muted = Color(0xFF827D6B);
const Color _border = Color(0xFFE5E0CC);

class RestaurantSidejobPage extends StatefulWidget {
  final VoidCallback? onDashboard;
  final VoidCallback? onPostSurplus;
  final VoidCallback? onHistory;
  final VoidCallback? onProfile;

  const RestaurantSidejobPage({
    super.key,
    this.onDashboard,
    this.onPostSurplus,
    this.onHistory,
    this.onProfile,
  });

  @override
  State<RestaurantSidejobPage> createState() =>
      _RestaurantSidejobPageState();
}

class _RestaurantSidejob {
  String title;
  String destination;
  String schedule;
  String packages;
  String reward;
  String status;
  String description;

  _RestaurantSidejob({
    required this.title,
    required this.destination,
    required this.schedule,
    required this.packages,
    required this.reward,
    required this.status,
    required this.description,
  });
}

class _RestaurantSidejobPageState
    extends State<RestaurantSidejobPage> {
  int _selectedFilter = 0;

  final List<_RestaurantSidejob> _jobs = [
    _RestaurantSidejob(
      title: 'Donasi Makanan Siap Saji',
      destination: 'Posko Peduli Sesama',
      schedule: '20 Des 2026 • 19:00 WIB',
      packages: '20 box makanan',
      reward: '150 Poin Rebite',
      status: 'Menunggu Claimer',
      description:
          'Pengantaran makanan siap saji untuk kegiatan donasi '
          'kepada masyarakat yang membutuhkan.',
    ),
    _RestaurantSidejob(
      title: 'Antar Paket Nasi & Lauk',
      destination: 'Panti Asuhan Kasih Bunda',
      schedule: '20 Des 2026 • 17:30 WIB',
      packages: '15 paket makanan',
      reward: 'Voucher 50%',
      status: 'Sedang Diambil',
      description:
          'Membutuhkan claimer untuk mengambil dan mengantarkan '
          'paket makanan ke lokasi tujuan.',
    ),
    _RestaurantSidejob(
      title: 'Distribusi Makanan Surplus',
      destination: 'Komunitas Peduli Medan',
      schedule: '19 Des 2026 • 16:00 WIB',
      packages: '10 paket makanan',
      reward: '100 Poin Rebite',
      status: 'Selesai',
      description:
          'Distribusi makanan surplus yang telah diselesaikan.',
    ),
  ];

  List<_RestaurantSidejob> get _filteredJobs {
    if (_selectedFilter == 1) {
      return _jobs
          .where((job) => job.status == 'Menunggu Claimer')
          .toList();
    }

    if (_selectedFilter == 2) {
      return _jobs
          .where((job) => job.status == 'Sedang Diambil')
          .toList();
    }

    if (_selectedFilter == 3) {
      return _jobs
          .where((job) => job.status == 'Selesai')
          .toList();
    }

    return _jobs;
  }

  int get _waiting =>
      _jobs.where((j) => j.status == 'Menunggu Claimer').length;

  int get _ongoing =>
      _jobs.where((j) => j.status == 'Sedang Diambil').length;

  int get _completed =>
      _jobs.where((j) => j.status == 'Selesai').length;

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _darkGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);

    final sidejobTheme = baseTheme.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        baseTheme.textTheme,
      ),
      primaryTextTheme: GoogleFonts.plusJakartaSansTextTheme(
        baseTheme.primaryTextTheme,
      ),
    );

    return Theme(
      data: sidejobTheme,
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isDesktop = constraints.maxWidth > 440;
                final double dashboardWidth =
                    isDesktop ? 440 : constraints.maxWidth;
                final double cornerRadius = isDesktop ? 28 : 0;

                return Container(
                  width: dashboardWidth,
                  height: constraints.maxHeight,
                  decoration: BoxDecoration(
                    color: _bg,
                    borderRadius: BorderRadius.circular(cornerRadius),
                    border: isDesktop
                        ? Border.all(color: const Color(0xFFD1C9A0))
                        : null,
                    boxShadow: isDesktop
                        ? [
                            BoxShadow(
                              color: _brown.withValues(alpha: 0.10),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ]
                        : [],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(cornerRadius),
                    child: Column(
                      children: [
                        _buildHeader(),

                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.all(18),
                            children: [
                              _buildWelcome(),
                              const SizedBox(height: 20),
                              _buildStatistics(),
                              const SizedBox(height: 24),
                              _buildCreateButton(),
                              const SizedBox(height: 24),
                              _buildSectionTitle(),
                              const SizedBox(height: 14),
                              _buildFilters(),
                              const SizedBox(height: 14),

                              if (_filteredJobs.isEmpty)
                                _buildEmpty()
                              else
                                ..._filteredJobs.map(
                                  (job) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 13,
                                    ),
                                    child: _buildJobCard(job),
                                  ),
                                ),

                              const SizedBox(height: 12),
                            ],
                          ),
                        ),

                        _buildBottomNav(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _green,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.work_outline_rounded,
              color: _cream,
              size: 23,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ReBite',
                  style: TextStyle(
                    color: _green,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'RESTAURANT PARTNER',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.2,
                    color: _muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _message('Belum ada notifikasi baru.'),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: _brown,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kelola Sidejob',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: _brown,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Pantau dan kelola pengantaran donasi makanan '
          'dari restoran Anda.',
          style: TextStyle(
            color: _muted,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.volunteer_activism_rounded,
                color: _cream,
                size: 29,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bagikan Kebaikan Bersama ReBite!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Buat misi pengantaran agar makanan '
                      'surplus dapat menjangkau lebih banyak orang.',
                      style: TextStyle(
                        color: _cream,
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            'Menunggu',
            _waiting,
            Icons.hourglass_top_rounded,
            _orange,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _statCard(
            'Diproses',
            _ongoing,
            Icons.delivery_dining_rounded,
            _green,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _statCard(
            'Selesai',
            _completed,
            Icons.check_circle_outline_rounded,
            _darkGreen,
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    String title,
    int value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: _muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateButton() {
    return SizedBox(
      height: 49,
      child: ElevatedButton.icon(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add_rounded, size: 21),
        label: const Text(
          'Buat Sidejob Baru',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _orange,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle() {
    return const Row(
      children: [
        Expanded(
          child: Text(
            'Daftar Sidejob',
            style: TextStyle(
              color: _brown,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Icon(Icons.list_alt_rounded, color: _green, size: 21),
      ],
    );
  }

  Widget _buildFilters() {
    const filters = [
      'Semua',
      'Menunggu',
      'Diproses',
      'Selesai',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(filters.length, (index) {
          final selected = _selectedFilter == index;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedFilter = index);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected ? _green : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? _green : _border,
                  ),
                ),
                child: Text(
                  filters[index],
                  style: TextStyle(
                    color: selected ? Colors.white : _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildJobCard(_RestaurantSidejob job) {
    final Color statusColor = job.status == 'Selesai'
        ? _green
        : job.status == 'Sedang Diambil'
            ? Colors.blue.shade700
            : _orange;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  job.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Icon(
                Icons.more_horiz_rounded,
                color: _muted,
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            job.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: _brown,
            ),
          ),
          const SizedBox(height: 12),
          _infoRow(Icons.location_on_outlined, job.destination),
          const SizedBox(height: 8),
          _infoRow(Icons.access_time_rounded, job.schedule),
          const SizedBox(height: 8),
          _infoRow(Icons.inventory_2_outlined, job.packages),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.card_giftcard_rounded,
                  color: _orange,
                  size: 17,
                ),
                const SizedBox(width: 7),
                const Text(
                  'Imbalan:',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    job.reward,
                    style: const TextStyle(
                      color: _green,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showDetail(job),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _green,
                    side: const BorderSide(color: _green),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Detail',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ),
              if (job.status == 'Menunggu Claimer') ...[
                const SizedBox(width: 9),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _closeJob(job),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Tutup Misi',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
              ],
              if (job.status == 'Sedang Diambil') ...[
                const SizedBox(width: 9),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _finishJob(job),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Selesaikan',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: _muted, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: _muted,
              fontSize: 10.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.work_off_outlined,
            size: 38,
            color: _muted,
          ),
          SizedBox(height: 10),
          Text(
            'Belum ada Sidejob',
            style: TextStyle(
              color: _brown,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Belum ada pekerjaan pada kategori ini.',
            style: TextStyle(color: _muted, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showCreateDialog() {
    final title = TextEditingController();
    final destination = TextEditingController();
    final packages = TextEditingController();
    final reward = TextEditingController();
    final description = TextEditingController();

    DateTime selectedDate = DateTime.now().add(
      const Duration(days: 1),
    );

    TimeOfDay selectedTime = const TimeOfDay(
      hour: 17,
      minute: 0,
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Buat Sidejob Baru',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: _brown,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _formField(title, 'Nama Sidejob'),
                      _formField(destination, 'Lokasi Tujuan'),
                      _formField(packages, 'Jumlah Paket Makanan'),
                      _formField(reward, 'Imbalan Claimer'),
                      _formField(
                        description,
                        'Deskripsi Sidejob',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.calendar_today,
                          color: _green,
                        ),
                        title: const Text(
                          'Tanggal Pengantaran',
                          style: TextStyle(fontSize: 11),
                        ),
                        subtitle: Text(
                          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        ),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );

                          if (date != null) {
                            updateDialog(() => selectedDate = date);
                          }
                        },
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.access_time,
                          color: _green,
                        ),
                        title: const Text(
                          'Waktu Pengantaran',
                          style: TextStyle(fontSize: 11),
                        ),
                        subtitle: Text(
                          selectedTime.format(context),
                        ),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: selectedTime,
                          );

                          if (time != null) {
                            updateDialog(() => selectedTime = time);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: _muted),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (title.text.trim().isEmpty ||
                        destination.text.trim().isEmpty ||
                        packages.text.trim().isEmpty ||
                        reward.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Lengkapi nama, tujuan, paket, dan imbalan.',
                          ),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      _jobs.insert(
                        0,
                        _RestaurantSidejob(
                          title: title.text.trim(),
                          destination: destination.text.trim(),
                          schedule:
                              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year} • ${selectedTime.format(context)}',
                          packages: packages.text.trim(),
                          reward: reward.text.trim(),
                          status: 'Menunggu Claimer',
                          description: description.text.trim(),
                        ),
                      );

                      _selectedFilter = 0;
                    });

                    Navigator.pop(dialogContext);
                    _message('Sidejob berhasil dibuat!');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Publikasikan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _formField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12),
          filled: true,
          fillColor: _bg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  void _showDetail(_RestaurantSidejob job) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detail Sidejob',
                  style: TextStyle(
                    color: _brown,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  job.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _green,
                  ),
                ),
                const SizedBox(height: 15),
                _infoRow(Icons.location_on, job.destination),
                const SizedBox(height: 12),
                _infoRow(Icons.calendar_month, job.schedule),
                const SizedBox(height: 12),
                _infoRow(Icons.inventory, job.packages),
                const SizedBox(height: 12),
                _infoRow(Icons.card_giftcard, job.reward),
                const SizedBox(height: 18),
                const Text(
                  'Deskripsi',
                  style: TextStyle(
                    color: _brown,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  job.description.isEmpty
                      ? 'Tidak ada deskripsi.'
                      : job.description,
                  style: const TextStyle(
                    color: _muted,
                    height: 1.5,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _closeJob(_RestaurantSidejob job) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tutup Sidejob?'),
        content: const Text(
          'Sidejob ini akan dihapus dari daftar misi yang tersedia.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Tutup Misi',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _jobs.remove(job));
      _message('Sidejob berhasil ditutup.');
    }
  }

  Future<void> _finishJob(_RestaurantSidejob job) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selesaikan Sidejob?'),
        content: const Text(
          'Tandai pekerjaan ini sebagai selesai?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Selesaikan'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => job.status = 'Selesai');
      _message('Status Sidejob diperbarui.');
    }
  }

  Widget _buildBottomNav() {
    return Container(
      height: 66,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          _navItem(
            Icons.dashboard_outlined,
            'Dashboard',
            widget.onDashboard,
          ),
          _navItem(
            Icons.add_circle_outline,
            'Post Surplus',
            widget.onPostSurplus,
          ),
          _navItem(
            Icons.work_outline,
            'Sidejob',
            null,
            active: true,
          ),
          _navItem(
            Icons.history,
            'Riwayat',
            widget.onHistory,
          ),
          _navItem(
            Icons.person_outline,
            'Profil',
            widget.onProfile,
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    bool active = false,
  }) {
    final color = active ? _orange : _muted;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
