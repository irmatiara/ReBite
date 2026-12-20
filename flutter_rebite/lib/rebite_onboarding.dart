import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'main.dart';
import 'rebite_login.dart';
import 'rebite_partner_claimer_signup.dart';
import 'rebite_route_tracker.dart';

void main() {
  runApp(const RebiteOnboardingApp());
}

class RebiteOnboardingApp extends StatelessWidget {
  const RebiteOnboardingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RebiteMultiProviderScope(
      child: MaterialApp(
        title: 'ReBite — Onboarding',
        debugShowCheckedModeBanner: false,
        theme: appThemeData,
        home: const RebiteOnboarding(),
      ),
    );
  }
}

// ============================================================================
// MODEL DATA & PROVIDER ONBOARDING
// ============================================================================
class OnboardingSlideFeature {
  final IconData icon;
  final String label;

  const OnboardingSlideFeature({required this.icon, required this.label});
}

class OnboardingSlideItemModel {
  final String stepTag;
  final String badgeText;
  final String titleNormal;
  final String titleHighlight;
  final String description;
  final List<OnboardingSlideFeature> features;

  const OnboardingSlideItemModel({
    required this.stepTag,
    required this.badgeText,
    required this.titleNormal,
    required this.titleHighlight,
    required this.description,
    required this.features,
  });
}

class OnboardingProvider extends ChangeNotifier {
  int _currentPage = 0; // State tipe int
  bool _showFeatureGrid = true; // State tipe bool (dikontrol Switch)

  // State tipe List<OnboardingSlideItemModel>
  final List<OnboardingSlideItemModel> _slides = const [
    OnboardingSlideItemModel(
      stepTag: 'Langkah 01 / 03',
      badgeText: 'Food Rescue',
      titleNormal: 'Selamatkan Makanan\n',
      titleHighlight: 'Surplus Terbaik',
      description:
          'Hubungkan pencari makanan dengan restoran partner yang memiliki sisa makanan layak makan dengan diskon besar atau gratis.',
      features: [
        OnboardingSlideFeature(icon: Icons.rice_bowl_rounded, label: 'Karbo & Lauk'),
        OnboardingSlideFeature(icon: Icons.bakery_dining_rounded, label: 'Roti & Pastry'),
        OnboardingSlideFeature(icon: Icons.eco_rounded, label: 'Sayur Segar'),
        OnboardingSlideFeature(icon: Icons.pets_rounded, label: 'Pakan Ternak'),
      ],
    ),
    OnboardingSlideItemModel(
      stepTag: 'Langkah 02 / 03',
      badgeText: 'Adil & Anonim',
      titleNormal: 'Label Anonim &\n',
      titleHighlight: 'Batas Kuota',
      description:
          'Privasi kualitas terjamin dengan label kategori anonim. Sistem limit klaim harian memastikan distribusi makanan merata.',
      features: [
        OnboardingSlideFeature(icon: Icons.lock_rounded, label: 'Privasi Terjamin'),
        OnboardingSlideFeature(icon: Icons.timer_outlined, label: 'Batas 3 Klaim/Hari'),
        OnboardingSlideFeature(icon: Icons.verified_user_rounded, label: 'Standar Higienis'),
        OnboardingSlideFeature(icon: Icons.balance_rounded, label: 'Pemerataan Hak'),
      ],
    ),
    OnboardingSlideItemModel(
      stepTag: 'Langkah 03 / 03',
      badgeText: 'Delivery Sidejob',
      titleNormal: 'Bantu Antar &\n',
      titleHighlight: 'Dapatkan Reward',
      description:
          'Jadilah kurir relawan untuk mengantarkan donasi makanan ke titik panti/homeless dan dapatkan poin serta voucher diskon.',
      features: [
        OnboardingSlideFeature(icon: Icons.delivery_dining_rounded, label: 'Misi Volunteer'),
        OnboardingSlideFeature(icon: Icons.confirmation_num_rounded, label: 'Voucher Diskon'),
        OnboardingSlideFeature(icon: Icons.volunteer_activism_rounded, label: 'Donasi Tunawisma'),
        OnboardingSlideFeature(icon: Icons.stars_rounded, label: 'Poin Amal'),
      ],
    ),
  ];

  int get currentPage => _currentPage;
  bool get showFeatureGrid => _showFeatureGrid;
  List<OnboardingSlideItemModel> get slides => _slides;
  bool get isLastPage => _currentPage == _slides.length - 1;

  void setPage(int index) {
    if (_currentPage == index) return;
    _currentPage = index;
    notifyListeners();
  }

  void toggleFeatureGrid(bool value) {
    if (_showFeatureGrid == value) return;
    _showFeatureGrid = value;
    notifyListeners();
  }
}

// ============================================================================
// HALAMAN UTAMA ONBOARDING
// ============================================================================
class RebiteOnboarding extends StatefulWidget {
  const RebiteOnboarding({super.key});

  @override
  State<RebiteOnboarding> createState() => _RebiteOnboardingState();
}

class _RebiteOnboardingState extends State<RebiteOnboarding> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToSlide(int index) {
    context.read<OnboardingProvider>().setPage(index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _onNextPressed(OnboardingProvider onboarding) {
    if (!onboarding.isLastPage) {
      _goToSlide(onboarding.currentPage + 1);
    } else {
      pushRebitePage(context, const RebiteLoginPage(), AppRoutes.login);
    }
  }

  void _showSignupRoleDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgLight,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusXl),
        title: Text('Pilih Jenis Akun', style: AppTypography.headingSmall),
        content: Text(
          'Silakan pilih jenis akun yang ingin Anda daftarkan.',
          style: AppTypography.bodySmall,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              pushRebitePage(
                context,
                const RebitePartnerClaimerSignupPage(initialRole: 'resto'),
                AppRoutes.partnerSignup,
              );
            },
            child: Text(
              'Mitra Restoran',
              style: AppTypography.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.brunswick,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              pushRebitePage(
                context,
                const RebitePartnerClaimerSignupPage(initialRole: 'claimer'),
                AppRoutes.claimerSignup,
              );
            },
            child: Text(
              'Claimer',
              style: AppTypography.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.tangerine,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // context.watch memantau perubahan slide aktif dan toggle grid fitur
    final onboarding = context.watch<OnboardingProvider>();

    return RebiteResponsiveFrame(
      desktopMaxWidth: 960,
      child: Column(
        children: [
          // Top Bar bersih di dalam frame sesuai rebite_onboarding.html (tanpa AppBar)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const RebiteBrandAvatar(radius: 20),
                TextButton(
                  onPressed: () => pushRebitePage(
                    context,
                    const RebiteLoginPage(),
                    AppRoutes.login,
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.muted.withValues(alpha: 0.12),
                    foregroundColor: AppColors.darkBrown,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.radiusPill,
                    ),
                  ),
                  child: Text(
                    'Lewati',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkBrown,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Carousel PageView menempati ruang utama secara fleksibel (Expanded)
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: onboarding.slides.length,
              onPageChanged: (index) =>
                  context.read<OnboardingProvider>().setPage(index),
              itemBuilder: (context, index) {
                return OnboardingSlideView(
                  slide: onboarding.slides[index],
                  slideIndex: index,
                );
              },
            ),
          ),
          OnboardingFooterControls(
            currentPage: onboarding.currentPage,
            totalPages: onboarding.slides.length,
            onDotTap: _goToSlide,
            onPrimaryPressed: () => _onNextPressed(onboarding),
            onSecondaryPressed: _showSignupRoleDialog,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAMPILAN SATU SLIDE ONBOARDING (Adaptif Portrait & Landscape)
// ============================================================================
class OnboardingSlideView extends StatelessWidget {
  final OnboardingSlideItemModel slide;
  final int slideIndex;

  const OnboardingSlideView({
    super.key,
    required this.slide,
    required this.slideIndex,
  });

  @override
  Widget build(BuildContext context) {
    final illustration = OnboardingIllustrationBox(
      slideIndex: slideIndex,
      badgeText: slide.badgeText,
    );

    final textSection = SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Tag langkah
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.tangerine.withValues(alpha: 0.12),
              borderRadius: AppRadius.radiusSm,
            ),
            child: Text(
              slide.stepTag.toUpperCase(),
              style: AppTypography.badge.copyWith(
                color: AppColors.tangerine,
                letterSpacing: 1.0,
              ),
            ),
          ),
          AppSpacing.verticalSm,
          // RichText membedakan judul utama & sorotan huruf miring
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTypography.serifDisplay,
              children: [
                TextSpan(text: slide.titleNormal),
                TextSpan(
                  text: slide.titleHighlight,
                  style: AppTypography.serifDisplayItalic,
                ),
              ],
            ),
          ),
          AppSpacing.verticalSm,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              slide.description,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final useHorizontalLayout = constraints.maxWidth >= 600;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.sm,
          ),
          child: useHorizontalLayout
              ? Row(
                  children: [
                    Expanded(child: illustration),
                    AppSpacing.horizontalLg,
                    Expanded(child: textSection),
                  ],
                )
              : Column(
                  children: [
                    Expanded(flex: 6, child: illustration),
                    AppSpacing.verticalLg,
                    Expanded(flex: 4, child: textSection),
                  ],
                ),
        );
      },
    );
  }
}

// ============================================================================
// KARTU ILUSTRASI ONBOARDING
// ============================================================================
class OnboardingIllustrationBox extends StatelessWidget {
  final int slideIndex;
  final String badgeText;

  const OnboardingIllustrationBox({
    super.key,
    required this.slideIndex,
    required this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.radiusXxl,
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: AppShadows.card,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: AppRadius.radiusXxl,
              child: CustomPaint(painter: _DotGridPainter()),
            ),
          ),
          Positioned(
            left: 14,
            top: 14,
            child: Icon(
              Icons.eco_rounded,
              size: 24,
              color: AppColors.border.withValues(alpha: 0.55),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.tangerine,
                borderRadius: AppRadius.radiusSm,
              ),
              child: Text(
                badgeText,
                style: AppTypography.caption.copyWith(
                  color: AppColors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: AppSpacing.paddingCard,
                child: _buildSlideVisual(slideIndex),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlideVisual(int index) {
    if (index == 0) {
      return SizedBox(
        width: 190,
        height: 155,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.vanilla.withValues(alpha: 0.5),
              ),
            ),
            Positioned(
              top: 14,
              left: 60,
              child: Container(
                width: 22,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.breadLight,
                  borderRadius: AppRadius.radiusSm,
                  border: Border.all(color: AppColors.darkBrown, width: 2),
                ),
                child: const Icon(
                  Icons.bakery_dining_rounded,
                  size: 14,
                  color: AppColors.breadDark,
                ),
              ),
            ),
            Positioned(
              top: 18,
              right: 52,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.leafGreen,
                  border: Border.all(color: AppColors.darkBrown, width: 1.5),
                ),
                child: const Icon(
                  Icons.grass_rounded,
                  size: 16,
                  color: AppColors.white,
                ),
              ),
            ),
            Positioned(
              bottom: 14,
              child: Container(
                width: 100,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.toteBag,
                  borderRadius: AppRadius.radiusLg,
                  border: Border.all(color: AppColors.darkBrown, width: 2.8),
                ),
                child: const Center(
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.brunswick,
                    child: Icon(
                      Icons.restaurant_rounded,
                      size: 18,
                      color: AppColors.vanilla,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (index == 1) {
      return SizedBox(
        width: 190,
        height: 155,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.vanilla.withValues(alpha: 0.5),
              ),
            ),
            Container(
              width: 96,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: AppRadius.radiusLg,
                border: Border.all(color: AppColors.darkBrown, width: 2.8),
              ),
              child: Center(
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: AppColors.tangerine.withValues(alpha: 0.16),
                  child: const Icon(
                    Icons.key_rounded,
                    color: AppColors.darkBrown,
                    size: 20,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 22,
              top: 24,
              child: CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.vanilla,
                child: Text(
                  '3/3',
                  style: AppTypography.badge.copyWith(
                    color: AppColors.darkBrown,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: 190,
      height: 155,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.vanilla.withValues(alpha: 0.5),
            ),
          ),
          Container(
            width: 108,
            height: 62,
            decoration: BoxDecoration(
              color: AppColors.brunswick,
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: AppColors.darkBrown, width: 2.5),
            ),
            child: const Center(
              child: Icon(
                Icons.delivery_dining_rounded,
                size: 32,
                color: AppColors.vanilla,
              ),
            ),
          ),
          Positioned(
            right: 22,
            top: 22,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.tangerine,
                borderRadius: AppRadius.radiusSm,
                border: Border.all(color: AppColors.darkBrown, width: 1.5),
              ),
              child: Text(
                '+POIN',
                style: AppTypography.caption.copyWith(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// FOOTER KONTROL (Dots + Tombol Selanjutnya + Daftar Akun Baru)
// ============================================================================
class OnboardingFooterControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onDotTap;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onSecondaryPressed;

  const OnboardingFooterControls({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onDotTap,
    required this.onPrimaryPressed,
    required this.onSecondaryPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isLastPage = currentPage == totalPages - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      color: AppColors.bgLight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              totalPages,
              (index) => GestureDetector(
                onTap: () => onDotTap(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: index == currentPage ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: index == currentPage
                        ? AppColors.brunswick
                        : AppColors.border,
                    borderRadius: AppRadius.radiusPill,
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.verticalMd,
          RebitePrimaryButton(
            label: isLastPage ? 'Mulai Sekarang' : 'Selanjutnya',
            onPressed: onPrimaryPressed,
          ),
          if (isLastPage) ...[
            AppSpacing.verticalSm,
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onSecondaryPressed,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.darkBrown,
                  side: const BorderSide(color: AppColors.border, width: 1.8),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  'Daftar Akun Baru',
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkBrown,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    const double spacing = 16.0;
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
