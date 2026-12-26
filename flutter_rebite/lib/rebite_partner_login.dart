import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'main.dart';
import 'rebite_login.dart';
import 'rebite_onboarding.dart';
import 'rebite_partner_claimer_signup.dart';
import 'rebite_restaurant_dashboard.dart';
import 'rebite_route_tracker.dart';
import 'session_storage.dart';

void main() {
  runApp(const RebitePartnerLoginApp());
}

class RebitePartnerLoginApp extends StatelessWidget {
  const RebitePartnerLoginApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RebiteMultiProviderScope(
      child: MaterialApp(
        title: 'ReBite — Portal Mitra Restoran',
        debugShowCheckedModeBanner: false,
        theme: appThemeData,
        home: const RebitePartnerLoginPage(),
      ),
    );
  }
}

// ============================================================================
// HALAMAN LOGIN MITRA RESTORAN
// ============================================================================
class RebitePartnerLoginPage extends StatefulWidget {
  const RebitePartnerLoginPage({super.key});

  @override
  State<RebitePartnerLoginPage> createState() => _RebitePartnerLoginPageState();
}

class _RebitePartnerLoginPageState extends State<RebitePartnerLoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isNavigating = false;

  void _fillDefaultAccount() {
    _emailController.text = RebiteAuthSession.defaultRestoEmail;
    _passwordController.text = RebiteAuthSession.defaultRestoPassword;
    context.read<AuthProvider>().clearError();
    showRebiteSnackBar(context, 'Akun default Mitra Restoran berhasil diisi.');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_isNavigating) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final success = auth.login(
      email: _emailController.text,
      password: _passwordController.text,
      role: 'resto',
    );

    if (success) {
      setState(() {
        _isNavigating = true;
      });
      FocusScope.of(context).unfocus();
      showRebiteSnackBar(
        context,
        'Berhasil masuk ke Dashboard Mitra (${_emailController.text.trim()})',
      );
      Future.delayed(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        RebiteRouteTracker.pushReplacement(
          context,
          const RebiteRestaurantDashboard(),
        );
      });
    } else {
      showRebiteSnackBar(
        context,
        'Kredensial tidak cocok. Silakan cek kembali atau daftar.',
        isError: true,
      );
    }
  }

  void _onRoleChanged(String newRole) {
    if (newRole == 'resto') return;
    context.read<AuthProvider>().setRole('claimer');
    showRebiteSnackBar(context, 'Beralih ke Portal Pencari / Claimer...');

    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      RebiteRouteTracker.pushReplacement(
        context,
        const RebiteLoginPage(),
        routeName: AppRoutes.login,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return RebiteResponsiveFrame(
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const ClampingScrollPhysics(),
        children: [
          RebiteHeroBanner(
            badgeText: 'PORTAL MITRA RESTORAN',
            badgeIcon: Icons.storefront_rounded,
            titlePrefix: 'Kelola Surplus Makanan, Atur Kuota, ',
            titleItalic: '& Berdayakan Komunitas.',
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
                  const RebiteWelcomeHeader(
                    eyebrow: 'MERCHANT DASHBOARD ACCESS',
                    title: 'Selamat Datang, Mitra Rebite',
                    eyebrowColor: AppColors.tangerine,
                  ),
                  AppSpacing.verticalLg,
                  RebiteRoleSegmentedButton(
                    selectedRole: 'resto',
                    onRoleChanged: _onRoleChanged,
                  ),
                  AppSpacing.verticalLg,
                  // Info box statis sesuai rebite_loginResto.html
                  const RebiteInfoBanner(
                    message: 'Kelola batasan kuota claim, jadwal pembagian makanan, post donasi homeless dengan sidejob pickup, atau distribusikan pakan ternak.',
                  ),
                  AppSpacing.verticalLg,
                  if (auth.errorMessage != null)
                    RebiteErrorBanner(message: auth.errorMessage!),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _fillDefaultAccount,
                      icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                      label: Text(
                        'Isi Akun Default',
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.tangerine,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.tangerine,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                  RebiteFormField(
                    label: 'Email Restoran / ID Mitra',
                    hintText: 'nama@gmail.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.mail_outline_rounded,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email restoran / ID mitra wajib diisi';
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
                    hintText: '••••••••',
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
                      if (value == null || value.trim().isEmpty) {
                        return 'Kata sandi wajib diisi';
                      }
                      return null;
                    },
                  ),
                  AppSpacing.verticalSm,
                  // Checkbox Ingat Saya & Link Lupa Sandi
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => context
                            .read<AuthProvider>()
                            .toggleRememberMe(!auth.rememberMe),
                        borderRadius: AppRadius.radiusSm,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: auth.rememberMe,
                              activeColor: AppColors.brunswick,
                              onChanged: (val) => context
                                  .read<AuthProvider>()
                                  .toggleRememberMe(val ?? false),
                            ),
                            Text('Ingat Saya', style: AppTypography.bodySmall),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => showRebiteSnackBar(
                          context,
                          'Instruksi pemulihan telah dikirim ke email mitra Anda.',
                        ),
                        child: Text(
                          'Lupa Sandi?',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.tangerine,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.verticalMd,
                  RebitePrimaryButton(
                    label: 'Masuk ke Dashboard Restoran',
                    onPressed: _handleLogin,
                  ),
                  AppSpacing.verticalLg,
                  RebiteAuthFooterLink(
                    promptText: 'Ingin bergabung sebagai mitra?',
                    actionText: 'Daftar Mitra Restoran Baru',
                    onTap: () => pushRebitePage(
                      context,
                      const RebitePartnerClaimerSignupPage(
                        initialRole: 'resto',
                      ),
                      AppRoutes.partnerSignup,
                    ),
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

// ============================================================================
// CAROUSEL FITUR UNGGULAN MITRA RESTORAN (PageView)
// ============================================================================
class PartnerFeatureCarousel extends StatefulWidget {
  const PartnerFeatureCarousel({super.key});

  @override
  State<PartnerFeatureCarousel> createState() => _PartnerFeatureCarouselState();
}

class _PartnerFeatureCarouselState extends State<PartnerFeatureCarousel> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const List<Map<String, dynamic>> _features = [
    {
      'icon': Icons.tune_rounded,
      'desc': 'Kelola batasan kuota claim surplus dan atur jadwal pembagian makanan secara fleksibel.',
    },
    {
      'icon': Icons.delivery_dining_rounded,
      'desc': 'Post donasi makanan homeless dengan penjemputan oleh relawan sidejob kurir terverifikasi.',
    },
    {
      'icon': Icons.pets_rounded,
      'desc': 'Salurkan sisa bahan organik ramah lingkungan tanpa terbuang sia-sia ke tempat pembuangan.',
    },
    {
      'icon': Icons.analytics_outlined,
      'desc': 'Pantau analitik pengurangan jejak karbon, tonase sampah terselamatkan, dan nilai CSR resto.',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.vanillaSoft,
        borderRadius: AppRadius.radiusMd,
        border: const Border(
          left: BorderSide(color: AppColors.tangerine, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 52,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _features.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                final item = _features[index];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      size: 18,
                      color: AppColors.tangerine,
                    ),
                    AppSpacing.horizontalSm,
                    Expanded(
                      child: Text(
                        item['desc'] as String,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.darkBrown,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          AppSpacing.verticalXs,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: List.generate(
              _features.length,
              (dotIndex) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentIndex == dotIndex ? 16 : 6,
                height: 4,
                decoration: BoxDecoration(
                  color: _currentIndex == dotIndex
                      ? AppColors.tangerine
                      : AppColors.borderAlt,
                  borderRadius: AppRadius.radiusPill,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
