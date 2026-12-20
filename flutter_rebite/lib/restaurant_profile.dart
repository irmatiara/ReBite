import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'rebite_route_tracker.dart';
import 'restaurant_history.dart';
import 'restaurant_sidejob.dart';
import 'session_storage.dart';

class RestaurantProfilePage extends StatefulWidget {
  const RestaurantProfilePage({super.key});

  @override
  State<RestaurantProfilePage> createState() =>
      _RestaurantProfilePageState();
}

class _RestaurantProfilePageState extends State<RestaurantProfilePage> {
  late RegisteredUser _profile;

  @override
  void initState() {
    super.initState();
    _profile = _getProfile();
  }

  RegisteredUser _getProfile() {
    final loggedInUser = SessionStorage.getItem('current_logged_user');
    final loggedInEmail = loggedInUser is Map
        ? loggedInUser['email']?.toString()
        : null;
    final user = loggedInEmail == null
        ? null
        : RebiteAuthSession.getUser(loggedInEmail);

    return user ??
        RebiteAuthSession.getUser(RebiteAuthSession.defaultRestoEmail) ??
        const RegisteredUser(
          email: RebiteAuthSession.defaultRestoEmail,
          password: RebiteAuthSession.defaultRestoPassword,
          role: 'resto',
          name: 'Mitra Restoran',
        );
  }

  Future<void> _editProfile() async {
    final formKey = GlobalKey<FormState>();
    var name = _profile.name;
    var category = _valueOrFallback(
      _profile.category,
      'Restoran / Rumah Makan',
    );
    var phone = _profile.phone ?? '';
    var address = _profile.address ?? '';

    final updatedProfile = await showDialog<RegisteredUser>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profil Mitra'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: _profile.email,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Email login',
                  ),
                ),
                TextFormField(
                  initialValue: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama restoran',
                  ),
                  onSaved: (value) => name = value?.trim() ?? '',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama restoran wajib diisi.'
                      : null,
                ),
                TextFormField(
                  initialValue: category,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Kategori usaha',
                  ),
                  onSaved: (value) => category = value?.trim() ?? '',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Kategori usaha wajib diisi.'
                      : null,
                ),
                TextFormField(
                  initialValue: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor telepon',
                  ),
                  onSaved: (value) => phone = value?.trim() ?? '',
                ),
                TextFormField(
                  initialValue: address,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Alamat restoran',
                  ),
                  onSaved: (value) => address = value?.trim() ?? '',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final form = formKey.currentState!;
              if (!form.validate()) return;
              form.save();
              Navigator.pop(
                dialogContext,
                RegisteredUser(
                  email: _profile.email,
                  password: _profile.password,
                  role: 'resto',
                  name: name,
                  category: category,
                  phone: phone.isEmpty ? null : phone,
                  address: address.isEmpty ? null : address,
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (updatedProfile == null || !mounted) return;
    final saved = RebiteAuthSession.registerUser(updatedProfile);
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil gagal disimpan.')),
      );
      return;
    }

    SessionStorage.setItem(
      'current_logged_user',
      updatedProfile.toMap(),
    );
    setState(() => _profile = updatedProfile);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil mitra berhasil diperbarui.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = _profile.name.trim().isEmpty
        ? 'R'
        : _profile.name.trim().substring(0, 1).toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(initial),
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildStatistics(),
                          const SizedBox(height: 22),
                          _buildInformationCard(),
                          const SizedBox(height: 20),
                          _buildEditMenu(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _buildBottomNav(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            Icons.volunteer_activism_outlined,
            '142',
            'Porsi Diselamatkan',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            Icons.work_outline,
            '18',
            'Misi Sidejob',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            Icons.description_outlined,
            '3',
            'Post Aktif',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBrown.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.vanillaSoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: 17, color: AppColors.brunswick),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.darkBrown,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 9,
              height: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBrown.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Mitra',
            style: TextStyle(
              color: AppColors.darkBrown,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          _ProfileDetail(
            icon: Icons.email_outlined,
            label: 'Email',
            value: _profile.email,
          ),
          const Divider(height: 1, color: AppColors.border),
          _ProfileDetail(
            icon: Icons.restaurant_outlined,
            label: 'Kategori usaha',
            value: _valueOrFallback(
              _profile.category,
              'Restoran / Rumah Makan',
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          _ProfileDetail(
            icon: Icons.phone_outlined,
            label: 'Nomor telepon',
            value: _valueOrFallback(_profile.phone, 'Belum diisi'),
          ),
          const Divider(height: 1, color: AppColors.border),
          _ProfileDetail(
            icon: Icons.location_on_outlined,
            label: 'Alamat restoran',
            value: _valueOrFallback(_profile.address, 'Belum diisi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEditMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'AKUN & KEMITRAAN',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkBrown.withValues(alpha: 0.03),
                blurRadius: 8,
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _editProfile,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                child: Row(
                  children: [
                    Container(
                      width: 29,
                      height: 29,
                      decoration: BoxDecoration(
                        color: AppColors.bgLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: AppColors.brunswick,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Edit Profil',
                        style: TextStyle(
                          color: AppColors.darkBrown,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _valueOrFallback(String? value, String fallback) {
    return value == null || value.trim().isEmpty ? fallback : value;
  }

  Widget _buildHeader(String initial) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.brunswick,
        boxShadow: [
          BoxShadow(
            color: AppColors.brunswick.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Profil Saya',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.vanilla.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.vanilla),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            size: 13,
                            color: AppColors.vanilla,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'MITRA RESTORAN',
                            style: TextStyle(
                              color: AppColors.vanilla,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.tangerine,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 27,
                        backgroundColor: AppColors.vanilla,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: AppColors.brunswick,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _profile.name.isEmpty
                                ? 'Mitra Restoran'
                                : _profile.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _profile.email,
                            style: const TextStyle(
                              color: AppColors.vanilla,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.vanilla.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _valueOrFallback(
                                _profile.category,
                                'Restoran / Rumah Makan',
                              ),
                              style: const TextStyle(
                                color: AppColors.vanilla,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Row(
            children: [
              _buildNavItem(
                context,
                Icons.dashboard_outlined,
                'Dashboard',
                false,
                () => Navigator.of(context).maybePop(),
              ),
              _buildNavItem(
                context,
                Icons.work_outline,
                'Sidejob',
                false,
                () => RebiteRouteTracker.push(
                  context,
                  const RestaurantSidejobPage(),
                ),
              ),
              _buildNavItem(
                context,
                Icons.history,
                'Riwayat',
                false,
                () => RebiteRouteTracker.push(
                  context,
                  const RestaurantHistoryPage(),
                ),
              ),
              _buildNavItem(
                context,
                Icons.person_outline,
                'Profil',
                true,
                null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label,
    bool active,
    VoidCallback? onTap,
  ) {
    final color = active ? AppColors.tangerine : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.vanillaSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.brunswick, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.darkBrown,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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
