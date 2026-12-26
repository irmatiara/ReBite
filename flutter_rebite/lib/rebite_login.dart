import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'main.dart';
import 'rebite_claimer_dashboard_map.dart';
import 'rebite_onboarding.dart';
import 'rebite_partner_claimer_signup.dart';
import 'rebite_partner_login.dart';
import 'rebite_route_tracker.dart';
import 'session_storage.dart';

void main() {
  runApp(const RebiteLoginApp());
}

class RebiteLoginApp extends StatelessWidget {
  const RebiteLoginApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RebiteMultiProviderScope(
      child: MaterialApp(
        title: 'ReBite — Login Claimer',
        debugShowCheckedModeBanner: false,
        theme: appThemeData,
        home: const RebiteLoginPage(),
      ),
    );
  }
}

// ============================================================================
// HALAMAN LOGIN CLAIMER
// ============================================================================
class RebiteLoginPage extends StatefulWidget {
  const RebiteLoginPage({super.key});

  @override
  State<RebiteLoginPage> createState() => _RebiteLoginPageState();
}

class _RebiteLoginPageState extends State<RebiteLoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _fillDefaultAccount() {
    _emailController.text = RebiteAuthSession.defaultClaimerEmail;
    _passwordController.text = RebiteAuthSession.defaultClaimerPassword;
    context.read<AuthProvider>().clearError();
    showRebiteSnackBar(context, 'Akun default Claimer berhasil diisi.');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final success = auth.login(
      email: _emailController.text,
      password: _passwordController.text,
      role: 'claimer',
    );

    if (success) {
      Navigator.push(
        context,
        RebiteRouteTracker.createPageRoute(const RebiteClaimerDashboardMap()),
      );
    }
  }

  void _onRoleChanged(String newRole) {
    if (newRole == 'claimer') return;
    context.read<AuthProvider>().setRole('resto');
    showRebiteSnackBar(context, 'Beralih ke Portal Mitra Restoran...');

    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      RebiteRouteTracker.pushReplacement(
        context,
        const RebitePartnerLoginPage(),
        routeName: AppRoutes.partnerLogin,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // context.watch memantau state bool & String? dari AuthProvider
    final auth = context.watch<AuthProvider>();

    return RebiteResponsiveFrame(
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const ClampingScrollPhysics(),
        children: [
          RebiteHeroBanner(
            badgeText: 'FOOD RESCUE PLATFORM',
            badgeIcon: Icons.volunteer_activism_rounded,
            titlePrefix: 'Every Meal Deserves a ',
            titleItalic: 'Second Chance.',
            gradientColors: const [
              AppColors.tangerineLight,
              AppColors.tangerine,
              AppColors.tangerineDeep,
            ],
            badgeBgColor: AppColors.darkBrown.withValues(alpha: 0.22),
            badgeBorderColor: AppColors.vanilla.withValues(alpha: 0.35),
            badgeIconColor: AppColors.vanilla,
            onTapLogo: () => pushRebitePage(
              context,
              const RebiteOnboarding(),
              AppRoutes.onboarding,
            ),
          ),
          const SizedBox(height: 56),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const RebiteWelcomeHeader(
                    eyebrow: 'HI THERE, WELCOME BACK',
                    title: 'Siap Menyelamatkan Makanan Hari Ini?',
                  ),
                  AppSpacing.verticalLg,
                  RebiteRoleSegmentedButton(
                    selectedRole: 'claimer',
                    onRoleChanged: _onRoleChanged,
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
                    label: 'Email / Username',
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
                    hintText: '••••••••',
                    controller: _passwordController,
                    obscureText: auth.obscurePassword,
                    prefixIcon: Icons.lock_outline_rounded,
                    suffixIcon: IconButton(
                      icon: Icon(
                        auth.obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.muted,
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
                  // Baris Checkbox Ingat Saya & Link Lupa Sandi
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
                          'Tautan reset sandi telah dikirim ke email terdaftar.',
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
                    label: 'Masuk sebagai Claimer',
                    onPressed: _handleLogin,
                  ),
                  AppSpacing.verticalLg,
                  RebiteAuthFooterLink(
                    promptText: 'Belum memiliki akun Rebite?',
                    actionText: 'Daftar Akun',
                    onTap: () => pushRebitePage(
                      context,
                      const RebitePartnerClaimerSignupPage(
                        initialRole: 'claimer',
                      ),
                      AppRoutes.claimerSignup,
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
// KOMPONEN UI & HELPER BERSAMA (Dipakai juga di Onboarding, Partner, Signup)
// ============================================================================

// ============================================================================
// 1. HELPER NOTIFIKASI (SnackBar Terpadu)
// ============================================================================
void showRebiteSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: isError ? AppColors.errorText : AppColors.darkBrown,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusMd,
        side: BorderSide(
          color: isError ? AppColors.errorBorder : AppColors.tangerine,
        ),
      ),
      duration: const Duration(seconds: 3),
      content: Row(
        children: [
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: isError ? AppColors.white : AppColors.tangerine,
            size: 18,
          ),
          AppSpacing.horizontalSm,
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.vanilla,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ============================================================================
// 2. NAVIGATION HELPER (MaterialPageRoute + Navigator.push)
// ============================================================================
void pushRebitePage(BuildContext context, Widget page, String routeName) {
  RebiteRouteTracker.lockRoute(routeName);
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      settings: RouteSettings(name: routeName),
      builder: (_) => page,
    ),
  );
}

// ============================================================================
// 3. RESPONSIVE & ADAPTIVE FRAME (MediaQuery + Orientation + LayoutBuilder)
// ============================================================================
class RebiteResponsiveFrame extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget? drawer;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Widget child;
  final double desktopMaxWidth;

  const RebiteResponsiveFrame({
    super.key,
    this.appBar,
    this.drawer,
    this.bottomNavigationBar,
    this.floatingActionButton,
    required this.child,
    this.desktopMaxWidth = 480,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: appBar,
      drawer: drawer,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          const IgnorePointer(
            child: Stack(
              children: [
                Positioned(
                  top: -100,
                  right: -80,
                  child: RebiteAmbientBlob(
                    size: 340,
                    color: AppColors.tangerine,
                    alpha: 0.13,
                  ),
                ),
                Positioned(
                  bottom: -120,
                  left: -90,
                  child: RebiteAmbientBlob(
                    size: 380,
                    color: AppColors.brunswick,
                    alpha: 0.12,
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: desktopMaxWidth),
                child: SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lingkaran gradasi dekoratif untuk latar belakang
class RebiteAmbientBlob extends StatelessWidget {
  final double size;
  final Color color;
  final double alpha;

  const RebiteAmbientBlob({
    super.key,
    required this.size,
    required this.color,
    this.alpha = 0.14,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0.0),
          ],
          radius: 0.65,
        ),
      ),
    );
  }
}

// ============================================================================
// 4. NAVIGASI: DRAWER & NAVIGATION BAR
// ============================================================================
class RebiteAuthDrawer extends StatelessWidget {
  final int currentIndex;

  const RebiteAuthDrawer({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final currentPerson = context.watch<AuthProvider>().currentPerson;

    return Drawer(
      backgroundColor: AppColors.bgLight,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 44, 20, 20),
            color: AppColors.brunswick,
            child: Row(
              children: [
                const RebiteBrandAvatar(radius: 26),
                AppSpacing.horizontalMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentPerson?.name ?? 'ReBite Food Rescue',
                        style: AppTypography.title.copyWith(
                          color: AppColors.vanilla,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppSpacing.verticalXs,
                      Text(
                        currentPerson?.email ?? 'Navigasi Portal ReBite',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.vanillaSoft,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: AppSpacing.paddingCard,
              children: [
                _DrawerNavItem(
                  icon: Icons.auto_awesome_rounded,
                  label: 'Onboarding Aplikasi',
                  selected: currentIndex == 0,
                  onTap: () {
                    Navigator.pop(context);
                    if (currentIndex != 0) {
                      pushRebitePage(
                        context,
                        const RebiteOnboarding(),
                        AppRoutes.onboarding,
                      );
                    }
                  },
                ),
                _DrawerNavItem(
                  icon: Icons.person_rounded,
                  label: 'Login Claimer',
                  selected: currentIndex == 1,
                  onTap: () {
                    Navigator.pop(context);
                    if (currentIndex != 1) {
                      pushRebitePage(
                        context,
                        const RebiteLoginPage(),
                        AppRoutes.login,
                      );
                    }
                  },
                ),
                _DrawerNavItem(
                  icon: Icons.storefront_rounded,
                  label: 'Portal Mitra Restoran',
                  selected: currentIndex == 2,
                  onTap: () {
                    Navigator.pop(context);
                    if (currentIndex != 2) {
                      pushRebitePage(
                        context,
                        const RebitePartnerLoginPage(),
                        AppRoutes.partnerLogin,
                      );
                    }
                  },
                ),
                _DrawerNavItem(
                  icon: Icons.person_add_alt_1_rounded,
                  label: 'Daftar Akun Baru',
                  selected: currentIndex == 3,
                  onTap: () {
                    Navigator.pop(context);
                    if (currentIndex != 3) {
                      pushRebitePage(
                        context,
                        const RebitePartnerClaimerSignupPage(),
                        AppRoutes.claimerSignup,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: selected,
      selectedTileColor: AppColors.vanilla.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
      leading: Icon(
        icon,
        color: selected ? AppColors.brunswick : AppColors.muted,
      ),
      title: Text(
        label,
        style: AppTypography.body.copyWith(
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? AppColors.brunswick : AppColors.darkBrown,
        ),
      ),
      onTap: onTap,
    );
  }
}

/// Bottom NavigationBar untuk berpindah antar portal auth & onboarding
class RebiteAuthNavigationBar extends StatelessWidget {
  final int currentIndex;

  const RebiteAuthNavigationBar({super.key, required this.currentIndex});

  void _onSelectTab(BuildContext context, int index) {
    if (index == currentIndex) return;
    switch (index) {
      case 0:
        pushRebitePage(context, const RebiteOnboarding(), AppRoutes.onboarding);
        break;
      case 1:
        pushRebitePage(context, const RebiteLoginPage(), AppRoutes.login);
        break;
      case 2:
        pushRebitePage(
          context,
          const RebitePartnerLoginPage(),
          AppRoutes.partnerLogin,
        );
        break;
      case 3:
        pushRebitePage(
          context,
          const RebitePartnerClaimerSignupPage(),
          AppRoutes.claimerSignup,
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      backgroundColor: AppColors.white,
      indicatorColor: AppColors.vanilla,
      height: 66,
      onDestinationSelected: (idx) => _onSelectTab(context, idx),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.auto_awesome_outlined),
          selectedIcon: Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.brunswick,
          ),
          label: 'Panduan',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded, color: AppColors.brunswick),
          label: 'Claimer',
        ),
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(
            Icons.storefront_rounded,
            color: AppColors.brunswick,
          ),
          label: 'Mitra',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_add_outlined),
          selectedIcon: Icon(
            Icons.person_add_rounded,
            color: AppColors.brunswick,
          ),
          label: 'Daftar',
        ),
      ],
    );
  }
}

// ============================================================================
// 5. REUSABLE BASIC COMPONENTS (CircleAvatar, Image, Icon, Text, RichText)
// ============================================================================
class RebiteBrandAvatar extends StatelessWidget {
  final double radius;
  final VoidCallback? onTap;

  const RebiteBrandAvatar({super.key, this.radius = 40, this.onTap});

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.bgLight,
        shape: BoxShape.circle,
        boxShadow: AppShadows.avatar,
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.vanilla,
        child: ClipOval(
          child: Image.asset(
            'assets/images/logo.png',
            width: radius * 1.45,
            height: radius * 1.45,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.restaurant_rounded,
              size: radius * 0.95,
              color: AppColors.brunswick,
            ),
          ),
        ),
      ),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}

/// Hero Banner yang menggabungkan gradient header + badge + RichText + Avatar tumpang
class RebiteHeroBanner extends StatelessWidget {
  final String badgeText;
  final IconData badgeIcon;
  final String titlePrefix;
  final String titleItalic;
  final List<Color> gradientColors;
  final Color badgeBgColor;
  final Color badgeBorderColor;
  final Color badgeIconColor;
  final VoidCallback? onTapLogo;

  const RebiteHeroBanner({
    super.key,
    required this.badgeText,
    required this.badgeIcon,
    required this.titlePrefix,
    required this.titleItalic,
    required this.gradientColors,
    required this.badgeBgColor,
    required this.badgeBorderColor,
    required this.badgeIconColor,
    this.onTapLogo,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 58),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
          ),
          child: Column(
            children: [
              // Align memposisikan badge tepat di tengah horizontal
              Align(
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBgColor,
                    borderRadius: AppRadius.radiusPill,
                    border: Border.all(color: badgeBorderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIcon, size: 14, color: badgeIconColor),
                      const SizedBox(width: 6),
                      Text(
                        badgeText,
                        style: AppTypography.badge.copyWith(
                          color: AppColors.vanilla,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.verticalMd,
              // RichText memadukan judul reguler dan aksen miring Playfair Display
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: AppTypography.serifDisplay.copyWith(
                    color: AppColors.white,
                  ),
                  children: [
                    TextSpan(text: titlePrefix),
                    TextSpan(
                      text: titleItalic,
                      style: AppTypography.serifDisplayItalic.copyWith(
                        color: AppColors.vanilla,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -44,
          child: RebiteBrandAvatar(radius: 40, onTap: onTapLogo),
        ),
      ],
    );
  }
}

/// Header pembuka di bawah logo dengan hierarki visual yang jelas
class RebiteWelcomeHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Color eyebrowColor;

  const RebiteWelcomeHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.eyebrowColor = AppColors.brunswick,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          eyebrow,
          textAlign: TextAlign.center,
          style: AppTypography.eyebrow.copyWith(color: eyebrowColor),
        ),
        AppSpacing.verticalXs,
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.headingMedium.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 6. DYNAMIC UI REUSABLE WIDGETS (SegmentedButton, TextFormField, Info & Error)
// ============================================================================
class RebiteRoleSegmentedButton extends StatelessWidget {
  final String selectedRole;
  final ValueChanged<String> onRoleChanged;
  final String claimerLabel;
  final String restoLabel;

  const RebiteRoleSegmentedButton({
    super.key,
    required this.selectedRole,
    required this.onRoleChanged,
    this.claimerLabel = 'Pencari / Claimer',
    this.restoLabel = 'Mitra Restoran',
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: [
        ButtonSegment<String>(
          value: 'claimer',
          icon: const Icon(Icons.person_rounded, size: 17),
          label: Text(
            claimerLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        ButtonSegment<String>(
          value: 'resto',
          icon: const Icon(Icons.storefront_rounded, size: 17),
          label: Text(restoLabel, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
      selected: {selectedRole},
      showSelectedIcon: false,
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.brunswick
              : AppColors.vanilla;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppColors.vanilla
              : AppColors.textMuted;
        }),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.borderAlt),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
        ),
        textStyle: WidgetStatePropertyAll(
          GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) {
          onRoleChanged(selection.first);
        }
      },
    );
  }
}

/// TextFormField standar ReBite dengan validasi bawaan form
class RebiteFormField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const RebiteFormField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTypography.labelUppercase),
        AppSpacing.verticalXs,
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          style: AppTypography.body.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.darkBrown,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTypography.body.copyWith(
              color: AppColors.hintMuted,
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: AppColors.white,
            prefixIcon: Icon(prefixIcon, color: AppColors.textMuted, size: 20),
            suffixIcon: suffixIcon,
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
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.radiusMd,
              borderSide: const BorderSide(
                color: AppColors.borderFocus,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppRadius.radiusMd,
              borderSide: const BorderSide(
                color: AppColors.errorIcon,
                width: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Kotak pesan error validasi yang konsisten di semua halaman form
class RebiteErrorBanner extends StatelessWidget {
  final String message;

  const RebiteErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: AppColors.errorBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.errorIcon,
            size: 20,
          ),
          AppSpacing.horizontalSm,
          Expanded(
            child: Text(
              message,
              style: AppTypography.caption.copyWith(
                color: AppColors.errorText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak informasi beraksen oranye di sebelah kiri
class RebiteInfoBanner extends StatelessWidget {
  final String message;

  const RebiteInfoBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.vanillaSoft,
        borderRadius: AppRadius.radiusMd,
        border: const Border(
          left: BorderSide(color: AppColors.tangerine, width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.tangerine,
          ),
          AppSpacing.horizontalSm,
          Expanded(
            child: Text(
              message,
              style: AppTypography.caption.copyWith(
                color: AppColors.darkBrown,
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol submit utama penuh lebar
class RebitePrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const RebitePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_forward_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brunswick,
        foregroundColor: AppColors.vanilla,
        elevation: 4,
        shadowColor: AppColors.brunswick.withValues(alpha: 0.3),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              style: AppTypography.button.copyWith(
                color: AppColors.vanilla,
                fontWeight: FontWeight.w800,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          AppSpacing.horizontalSm,
          Icon(icon, size: 20),
        ],
      ),
    );
  }
}

/// Footer tautan navigasi menggunakan RichText
class RebiteAuthFooterLink extends StatelessWidget {
  final String promptText;
  final String actionText;
  final VoidCallback onTap;

  const RebiteAuthFooterLink({
    super.key,
    required this.promptText,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
          children: [
            TextSpan(text: '$promptText '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: onTap,
                child: Text(
                  actionText,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkBrown,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.tangerine,
                    decorationThickness: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 7. BOTTOM SHEET DAFTAR AKUN (TextField Pencarian + ListView<RegisteredUser>)
// ============================================================================
void showRegisteredPeopleSheet(
  BuildContext context, {
  required String roleFilter,
  required ValueChanged<RegisteredUser> onSelectPerson,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.bgLight,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _RegisteredPeopleSheetContent(
      roleFilter: roleFilter,
      onSelectPerson: onSelectPerson,
    ),
  );
}

class _RegisteredPeopleSheetContent extends StatefulWidget {
  final String roleFilter;
  final ValueChanged<RegisteredUser> onSelectPerson;

  const _RegisteredPeopleSheetContent({
    required this.roleFilter,
    required this.onSelectPerson,
  });

  @override
  State<_RegisteredPeopleSheetContent> createState() =>
      _RegisteredPeopleSheetContentState();
}

class _RegisteredPeopleSheetContentState
    extends State<_RegisteredPeopleSheetContent> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // context.watch membaca List<Person> secara reaktif dari AuthProvider
    final allPeople = context.watch<AuthProvider>().peopleByRole(
      widget.roleFilter,
    );
    final filtered = allPeople.where((person) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return person.name.toLowerCase().contains(q) ||
          person.email.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pilih Akun Tersimpan (${widget.roleFilter == 'resto' ? 'Mitra' : 'Claimer'})',
            style: AppTypography.title,
          ),
          AppSpacing.verticalSm,
          // TextField non-form untuk pencarian cepat daftar Person
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _query = val),
            decoration: InputDecoration(
              hintText: 'Cari nama atau email...',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: AppSpacing.paddingInput,
              border: OutlineInputBorder(
                borderRadius: AppRadius.radiusMd,
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          AppSpacing.verticalMd,
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: filtered.isEmpty
                ? const Center(child: Text('Belum ada akun yang cocok.'))
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => AppSpacing.verticalSm,
                    itemBuilder: (context, index) {
                      final person = filtered[index];
                      return ListTile(
                        tileColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.radiusMd,
                          side: const BorderSide(color: AppColors.borderAlt),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.vanilla,
                          child: Icon(
                            person.role == 'resto'
                                ? Icons.storefront_rounded
                                : Icons.person_rounded,
                            color: AppColors.brunswick,
                          ),
                        ),
                        title: Text(
                          person.name,
                          style: AppTypography.bodyLarge,
                        ),
                        subtitle: Text(
                          person.email,
                          style: AppTypography.caption,
                        ),
                        trailing: const Icon(
                          Icons.login_rounded,
                          color: AppColors.tangerine,
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          widget.onSelectPerson(person);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
