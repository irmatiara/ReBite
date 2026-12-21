import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'main.dart';
import 'rebite_claimer_dashboard_map.dart';
import 'rebite_login.dart';
import 'rebite_onboarding.dart';
import 'rebite_partner_login.dart';
import 'rebite_restaurant_dashboard.dart';
import 'rebite_route_tracker.dart';
import 'session_storage.dart';

void main() {
  runApp(const RebiteSignupApp());
}

class RebiteSignupApp extends StatelessWidget {
  final String initialRole;

  const RebiteSignupApp({super.key, this.initialRole = 'claimer'});

  @override
  Widget build(BuildContext context) {
    return RebiteMultiProviderScope(
      child: MaterialApp(
        title: 'ReBite — Pendaftaran Akun',
        debugShowCheckedModeBanner: false,
        theme: appThemeData,
        home: RebitePartnerClaimerSignupPage(initialRole: initialRole),
      ),
    );
  }
}

/// Alias navigasi khusus pendaftaran Mitra Restoran
class RebitePartnerSignupPage extends StatelessWidget {
  const RebitePartnerSignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const RebitePartnerClaimerSignupPage(initialRole: 'resto');
  }
}

/// Alias navigasi khusus pendaftaran Claimer
class RebiteClaimerSignupPage extends StatelessWidget {
  const RebiteClaimerSignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const RebitePartnerClaimerSignupPage(initialRole: 'claimer');
  }
}

// ============================================================================
// PROVIDER STATE DINAMIS FORMULIR PENDAFTARAN
// ============================================================================
class SignupFormProvider extends ChangeNotifier {
  static const List<String> restoCategories = [
    'Restoran / Rumah Makan',
    'Bakery & Toko Roti',
    'Jasa Katering',
    'Supermarket / Toko Buah',
    'Penyedia Pakan / Lainnya',
  ];

  static const List<String> availableInterests = [
    'Karbo & Lauk',
    'Roti & Pastry',
    'Sayur Segar',
    'Pakan Ternak',
  ];

  String _selectedCategory =
      restoCategories.first; // State String (DropdownMenu)
  String _serviceFocus = 'food_rescue'; // State String (Radio)
  int _dailyQuota = 5; // State int (Slider)
  final List<String> _selectedInterests = [
    'Karbo & Lauk',
  ]; // State List (FilterChip)
  DateTime? _selectedDate; // State DatePicker
  TimeOfDay? _preferredTime; // State TimePicker
  bool _acceptTerms = false; // State bool (Checkbox)

  String get selectedCategory => _selectedCategory;
  String get serviceFocus => _serviceFocus;
  int get dailyQuota => _dailyQuota;
  List<String> get selectedInterests => List.unmodifiable(_selectedInterests);
  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get preferredTime => _preferredTime;
  bool get acceptTerms => _acceptTerms;

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setServiceFocus(String focus) {
    _serviceFocus = focus;
    notifyListeners();
  }

  void setDailyQuota(int value) {
    _dailyQuota = value;
    notifyListeners();
  }

  void toggleInterest(String tag) {
    if (_selectedInterests.contains(tag)) {
      _selectedInterests.remove(tag);
    } else {
      _selectedInterests.add(tag);
    }
    notifyListeners();
  }

  void setDate(DateTime? date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setPreferredTime(TimeOfDay? time) {
    _preferredTime = time;
    notifyListeners();
  }

  void setAcceptTerms(bool value) {
    _acceptTerms = value;
    notifyListeners();
  }

  void reset() {
    _selectedCategory = restoCategories.first;
    _serviceFocus = 'food_rescue';
    _dailyQuota = 5;
    _selectedInterests
      ..clear()
      ..add('Karbo & Lauk');
    _selectedDate = null;
    _preferredTime = null;
    _acceptTerms = false;
    notifyListeners();
  }
}

// ============================================================================
// HALAMAN PENDAFTARAN CLAIMER & MITRA RESTORAN
// ============================================================================
class RebitePartnerClaimerSignupPage extends StatefulWidget {
  final String initialRole;

  const RebitePartnerClaimerSignupPage({
    super.key,
    this.initialRole = 'claimer',
  });

  @override
  State<RebitePartnerClaimerSignupPage> createState() =>
      _RebitePartnerClaimerSignupPageState();
}

class _RebitePartnerClaimerSignupPageState
    extends State<RebitePartnerClaimerSignupPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers untuk Claimer
  final TextEditingController _claimerNameController = TextEditingController();
  final TextEditingController _claimerPhoneController = TextEditingController();

  // Controllers untuk Mitra Restoran
  final TextEditingController _restoNameController = TextEditingController();
  final TextEditingController _restoAddressController = TextEditingController();

  // Controllers bersama
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole == 'resto' ? 'resto' : 'claimer';
  }

  @override
  void dispose() {
    _claimerNameController.dispose();
    _claimerPhoneController.dispose();
    _restoNameController.dispose();
    _restoAddressController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignup() {
    final auth = context.read<AuthProvider>();
    final signupForm = context.read<SignupFormProvider>();
    auth.clearError();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!signupForm.acceptTerms) {
      auth.setError('Harap setujui Syarat & Ketentuan terlebih dahulu.');
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final isResto = _selectedRole == 'resto';

    // Membuat objek RegisteredUser baru dari input form + state dynamic UI
    final selectedTime = signupForm.preferredTime;
    final formattedTime = selectedTime != null
        ? '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}'
        : null;

    final newUser = RegisteredUser(
      name: isResto
          ? _restoNameController.text.trim()
          : _claimerNameController.text.trim(),
      email: email,
      password: password,
      role: _selectedRole,
      phone: isResto ? null : _claimerPhoneController.text.trim(),
      category: isResto ? signupForm.selectedCategory : null,
      address: isResto ? _restoAddressController.text.trim() : null,
      date: signupForm.selectedDate?.toIso8601String(),
      preferredTime: formattedTime,
      dailyQuota: signupForm.dailyQuota,
      interests: signupForm.selectedInterests,
      isVolunteer: signupForm.serviceFocus == 'volunteer_courier',
    );

    final registered = auth.registerPerson(newUser);
    if (!registered) return;

    showRebiteSnackBar(
      context,
      isResto
          ? 'Pendaftaran Mitra Restoran berhasil! Mengalihkan ke dashboard...'
          : 'Pendaftaran Claimer berhasil! Mengalihkan ke dashboard...',
    );

    Future.delayed(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      final dest = isResto
          ? const RebiteRestaurantDashboard()
          : const RebiteClaimerDashboardMap();
      Navigator.push(context, RebiteRouteTracker.createPageRoute(dest));
    });
  }

  void _navigateToLogin() {
    if (_selectedRole == 'resto') {
      pushRebitePage(
        context,
        const RebitePartnerLoginPage(),
        AppRoutes.partnerLogin,
      );
    } else {
      pushRebitePage(context, const RebiteLoginPage(), AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isResto = _selectedRole == 'resto';
    // context.watch memantau AuthProvider dan SignupFormProvider
    final auth = context.watch<AuthProvider>();
    final signupForm = context.watch<SignupFormProvider>();

    return RebiteResponsiveFrame(
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const ClampingScrollPhysics(),
        children: [
          RebiteHeroBanner(
            badgeText: 'PENDAFTARAN REBITE',
            badgeIcon: Icons.person_add_alt_1_rounded,
            titlePrefix: 'Bergabung dalam Ekosistem ',
            titleItalic: 'Penyelamat Makanan.',
            gradientColors: const [
              AppColors.brunswick,
              AppColors.brunswickDark,
            ],
            badgeBgColor: AppColors.tangerine.withValues(alpha: 0.2),
            badgeBorderColor: AppColors.tangerine.withValues(alpha: 0.4),
            badgeIconColor: AppColors.tangerine,
            onTapLogo: () => pushRebitePage(
              context,
              const RebiteOnboarding(),
              AppRoutes.onboarding,
            ),
          ),
          const SizedBox(height: 56),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RebiteWelcomeHeader(
                    eyebrow: 'CREATE YOUR ACCOUNT',
                    title: isResto
                        ? 'Daftar Mitra Restoran'
                        : 'Daftar sebagai Claimer',
                    eyebrowColor: AppColors.tangerine,
                  ),
                  AppSpacing.verticalLg,
                  RebiteRoleSegmentedButton(
                    selectedRole: _selectedRole,
                    claimerLabel: 'Claimer',
                    restoLabel: 'Mitra Restoran',
                    onRoleChanged: (role) {
                      setState(() => _selectedRole = role);
                      context.read<AuthProvider>().clearError();
                    },
                  ),
                  AppSpacing.verticalLg,
                  RebiteInfoBanner(
                    message: isResto
                        ? 'Daftarkan usaha Anda untuk mengelola kuota surplus makanan, jadwalkan donasi homeless, atau distribusikan pakan ternak.'
                        : 'Dapatkan akses peta food bank terdekat, notifikasi diskon besar & makanan gratis, serta kesempatan sidejob antar makanan.',
                  ),
                  AppSpacing.verticalLg,
                  if (auth.errorMessage != null)
                    RebiteErrorBanner(message: auth.errorMessage!),

                  // ── KOLOM KHUSUS CLAIMER ──
                  if (!isResto) ...[
                    RebiteFormField(
                      label: 'Nama Lengkap',
                      hintText: 'Nama sesuai identitas',
                      controller: _claimerNameController,
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama lengkap wajib diisi'
                          : null,
                    ),
                    AppSpacing.verticalMd,
                    RebiteFormField(
                      label: 'Nomor WhatsApp / HP',
                      hintText: '08123456789',
                      controller: _claimerPhoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nomor WhatsApp/HP wajib diisi'
                          : null,
                    ),
                    AppSpacing.verticalMd,
                  ],

                  // ── KOLOM KHUSUS MITRA RESTORAN ──
                  if (isResto) ...[
                    RebiteFormField(
                      label: 'Nama Restoran / Toko',
                      hintText: 'Contoh: Dapur Kebajikan',
                      controller: _restoNameController,
                      prefixIcon: Icons.storefront_outlined,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama usaha wajib diisi'
                          : null,
                    ),
                    AppSpacing.verticalMd,
                    Text('KATEGORI USAHA', style: AppTypography.labelUppercase),
                    AppSpacing.verticalXs,
                    // Material 3 DropdownMenu untuk pilihan kategori usaha
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return DropdownMenu<String>(
                          width: constraints.maxWidth,
                          initialSelection: signupForm.selectedCategory,
                          leadingIcon: const Icon(
                            Icons.description_outlined,
                            color: AppColors.textMuted,
                          ),
                          inputDecorationTheme: InputDecorationTheme(
                            filled: true,
                            fillColor: AppColors.white,
                            contentPadding: AppSpacing.paddingInput,
                            border: OutlineInputBorder(
                              borderRadius: AppRadius.radiusMd,
                              borderSide: const BorderSide(
                                color: AppColors.borderAlt,
                                width: 1.8,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppRadius.radiusMd,
                              borderSide: const BorderSide(
                                color: AppColors.borderAlt,
                                width: 1.8,
                              ),
                            ),
                          ),
                          dropdownMenuEntries: SignupFormProvider
                              .restoCategories
                              .map(
                                (cat) => DropdownMenuEntry<String>(
                                  value: cat,
                                  label: cat,
                                ),
                              )
                              .toList(),
                          onSelected: (value) {
                            if (value != null) {
                              context.read<SignupFormProvider>().setCategory(
                                value,
                              );
                            }
                          },
                        );
                      },
                    ),
                    AppSpacing.verticalMd,
                    RebiteFormField(
                      label: 'Alamat Lengkap Usaha',
                      hintText: 'Jl. Sudirman No. 12, Medan',
                      controller: _restoAddressController,
                      prefixIcon: Icons.location_on_outlined,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Alamat lengkap usaha wajib diisi'
                          : null,
                    ),
                    AppSpacing.verticalMd,
                  ],

                  // ── KOLOM BERSAMA (Email & Password) ──
                  RebiteFormField(
                    label: 'Email / Akun',
                    hintText: 'nama@gmail.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.mail_outline_rounded,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email wajib diisi';
                      }

                      if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,}$')
                          .hasMatch(value.trim())) {
                        return 'Format email tidak valid';
                      }
                      return null;
                    },
                  ),
                  AppSpacing.verticalMd,
                  RebiteFormField(
                    label: 'Kata Sandi',
                    hintText: 'Minimal 8 karakter',
                    controller: _passwordController,
                    obscureText: auth.obscurePassword,
                    prefixIcon: Icons.lock_outline_rounded,
                    suffixIcon: IconButton(
                      icon: Icon(
                        auth.obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      onPressed: () =>
                          context.read<AuthProvider>().toggleObscurePassword(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 8) {
                        return 'Kata sandi minimal 8 karakter';
                      }
                      return null;
                    },
                  ),
                  AppSpacing.verticalMd,

                  // ── CHECKBOX SYARAT & KETENTUAN ──
                  InkWell(
                    onTap: () => context
                        .read<SignupFormProvider>()
                        .setAcceptTerms(!signupForm.acceptTerms),
                    borderRadius: AppRadius.radiusSm,
                    child: Row(
                      children: [
                        Checkbox(
                          value: signupForm.acceptTerms,
                          activeColor: AppColors.brunswick,
                          onChanged: (val) => context
                              .read<SignupFormProvider>()
                              .setAcceptTerms(val ?? false),
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                              children: [
                                const TextSpan(text: 'Saya menyetujui '),
                                TextSpan(
                                  text: 'Syarat & Ketentuan',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.tangerine,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' serta Kebijakan Privasi Rebite.',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.verticalLg,

                  RebitePrimaryButton(
                    label: isResto
                        ? 'Daftar sebagai Mitra Restoran'
                        : 'Buat Akun Claimer',
                    onPressed: _handleSignup,
                  ),
                  AppSpacing.verticalXl,
                  RebiteAuthFooterLink(
                    promptText: 'Sudah memiliki akun?',
                    actionText: 'Masuk Ke Portal Login',
                    onTap: _navigateToLogin,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
