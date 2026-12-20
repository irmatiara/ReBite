import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Warna Utama (Brand Colors)
  static const Color darkBrown = Color(0xFF2E2910);
  static const Color brunswick = Color(0xFF2C5745);
  static const Color brunswickDark = Color(0xFF1E3F32);
  static const Color vanilla = Color(0xFFEBE3A7);
  static const Color vanillaSoft = Color(0xFFFAF7E8);
  static const Color tangerine = Color(0xFFEB7D00);
  static const Color tangerineHover = Color(0xFFD47000);

  // Background & Netral
  static const Color bgLight = Color(0xFFF7F5EB);
  static const Color canvasBg = Color(0xFFE2DFD2);
  static const Color white = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF736E58);
  static const Color textMuted = Color(0xFF6B654C);
  static const Color hintMuted = Color(0xFFA09A82);
  static const Color border = Color(0xFFD1C9A0);
  static const Color borderAlt = Color(0xFFD8D0A8);
  static const Color borderFocus = Color(0xFFEB7D00);

  // Gradien & Aksen Tambahan
  static const Color tangerineLight = Color(0xFFF28B1A);
  static const Color tangerineDeep = Color(0xFFD66F00);

  // Indikator Status & Alert
  static const Color red = Color(0xFFDC2626);
  static const Color redAlert = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFFECEB);
  static const Color errorBorder = Color(0xFFF5A3A0);
  static const Color errorIcon = Color(0xFFD32F2F);
  static const Color errorText = Color(0xFFB71C1C);
  static const Color green = Color(0xFF16A34A);
  static const Color greenStatus = Color(0xFF16A34A);

  // Warna Ilustrasi Onboarding
  static const Color breadLight = Color(0xFFD2B48C);
  static const Color breadDark = Color(0xFF8B4513);
  static const Color baguette = Color(0xFFCD7F32);
  static const Color leafGreen = Color(0xFF228B22);
  static const Color toteBag = Color(0xFFE5D9B6);
}

// Konstanta top-level untuk backward compatibility
const Color kDarkBrown = AppColors.darkBrown;
const Color kBrunswick = AppColors.brunswick;
const Color kBrunswickDark = AppColors.brunswickDark;
const Color kVanilla = AppColors.vanilla;
const Color kVanillaSoft = AppColors.vanillaSoft;
const Color kTangerine = AppColors.tangerine;
const Color kTangerineHover = AppColors.tangerineHover;
const Color kBgLight = AppColors.bgLight;
const Color kWhite = AppColors.white;
const Color kMuted = AppColors.muted;
const Color kTextMuted = AppColors.textMuted;
const Color kBorder = AppColors.border;
const Color kBorderAlt = AppColors.borderAlt;
const Color kRed = AppColors.red;
const Color kRedAlert = AppColors.redAlert;
const Color kGreen = AppColors.green;
const Color kGreenStatus = AppColors.greenStatus;

// ============================================================================
// 2. SPACING & PADDING (AppSpacing)
// ============================================================================
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  // Vertical Spacers (SizedBox)
  static const SizedBox verticalXs = SizedBox(height: xs);
  static const SizedBox verticalSm = SizedBox(height: sm);
  static const SizedBox verticalMd = SizedBox(height: md);
  static const SizedBox verticalLg = SizedBox(height: lg);
  static const SizedBox verticalXl = SizedBox(height: xl);
  static const SizedBox verticalXxl = SizedBox(height: xxl);
  static const SizedBox verticalXxxl = SizedBox(height: xxxl);

  // Horizontal Spacers (SizedBox)
  static const SizedBox horizontalXs = SizedBox(width: xs);
  static const SizedBox horizontalSm = SizedBox(width: sm);
  static const SizedBox horizontalMd = SizedBox(width: md);
  static const SizedBox horizontalLg = SizedBox(width: lg);
  static const SizedBox horizontalXl = SizedBox(width: xl);

  // Padding Presets
  static const EdgeInsets paddingPage = EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  static const EdgeInsets paddingCard = EdgeInsets.all(16);
  static const EdgeInsets paddingInput = EdgeInsets.symmetric(horizontal: 16, vertical: 14);
}

// ============================================================================
// 3. UKURAN KOMPONEN & RADIUS (AppRadius)
// ============================================================================
class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double frame = 32.0;
  static const double pill = 999.0;

  static final BorderRadius radiusSm = BorderRadius.circular(sm);
  static final BorderRadius radiusMd = BorderRadius.circular(md);
  static final BorderRadius radiusLg = BorderRadius.circular(lg);
  static final BorderRadius radiusXl = BorderRadius.circular(xl);
  static final BorderRadius radiusXxl = BorderRadius.circular(xxl);
  static final BorderRadius radiusFrame = BorderRadius.circular(frame);
  static final BorderRadius radiusPill = BorderRadius.circular(pill);
}

// ============================================================================
// 4. TYPOGRAPHY & FONT STYLES (AppTypography - Plus Jakarta Sans & Playfair)
// ============================================================================
class AppTypography {
  static TextStyle get serifDisplay => GoogleFonts.playfairDisplay(
    fontSize: 23,
    fontWeight: FontWeight.w700,
    color: AppColors.darkBrown,
    height: 1.25,
  );

  static TextStyle get serifDisplayItalic => GoogleFonts.playfairDisplay(
    fontSize: 23,
    fontWeight: FontWeight.w700,
    fontStyle: FontStyle.italic,
    color: AppColors.brunswick,
    height: 1.25,
  );

  static TextStyle get eyebrow => GoogleFonts.plusJakartaSans(
    fontSize: 11.5,
    fontWeight: FontWeight.w800,
    color: AppColors.brunswick,
    letterSpacing: 1.1,
  );

  static TextStyle get labelUppercase => GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    color: AppColors.darkBrown,
    letterSpacing: 0.6,
  );
  static TextStyle get headingLarge => GoogleFonts.plusJakartaSans(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: AppColors.darkBrown,
    height: 1.25,
  );

  static TextStyle get headingMedium => GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.darkBrown,
    height: 1.3,
  );

  static TextStyle get headingSmall => GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.darkBrown,
  );

  static TextStyle get title => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.darkBrown,
  );

  static TextStyle get bodyLarge => GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.darkBrown,
  );

  static TextStyle get body => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.darkBrown,
    height: 1.5,
  );

  static TextStyle get bodySmall => GoogleFonts.plusJakartaSans(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
  );

  static TextStyle get caption => GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
  );

  static TextStyle get button => GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  static TextStyle get badge => GoogleFonts.plusJakartaSans(
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    color: AppColors.brunswick,
  );
}

// ============================================================================
// 5. SHADOW & ELEVASI (AppShadows)
// ============================================================================
class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get frame => [
    BoxShadow(
      color: AppColors.darkBrown.withValues(alpha: 0.14),
      blurRadius: 40,
      offset: const Offset(0, 18),
    ),
  ];

  static List<BoxShadow> get avatar => [
    BoxShadow(
      color: AppColors.darkBrown.withValues(alpha: 0.15),
      blurRadius: 22,
      offset: const Offset(0, 8),
    ),
  ];
}

// ============================================================================
// 6. MATERIAL DESIGN 3 THEME DATA
// ============================================================================
ThemeData get appThemeData => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: AppColors.bgLight,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.brunswick,
    primary: AppColors.brunswick,
    secondary: AppColors.tangerine,
    surface: AppColors.bgLight,
  ),
  textTheme: GoogleFonts.plusJakartaSansTextTheme(),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.brunswick,
    foregroundColor: AppColors.vanilla,
    elevation: 0,
  ),
);
