// =============================================================================
// FILE : lib/utils/theme/app_theme.dart
// FUNGSI: Pusat semua design token PDAM — warna, tipografi, dekorasi, dan
//         widget reusable. Import file ini di setiap screen yang membutuhkan
//         gaya visual seragam.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// =============================================================================
// 1. WARNA (AppColors)
// =============================================================================
abstract final class AppColors {
  // ── Palet Biru Navy (Background utama) ────────────────────────────────────
  static const Color deepNavy     = Color(0xFF081428); // Biru paling gelap
  static const Color darkNavy     = Color(0xFF0D1F3C); // Navbar, header
  static const Color mediumNavy   = Color(0xFF0F2750); // Tengah gradient
  static const Color navyOverlay  = Color(0xCC0D1F3C); // Overlay semi-transparan

  // ── Palet Biru Aksen (Tombol, highlight) ──────────────────────────────────
  static const Color primaryBlue  = Color(0xFF1565C0); // Biru utama tombol
  static const Color mediumBlue   = Color(0xFF1976D2); // Hover state
  static const Color lightBlue    = Color(0xFF42A5F5); // Aksen tipis
  static const Color cyanAccent   = Color(0xFF29B6F6); // Gelembung air, ikon

  // ── Palet Kartu & Surface ─────────────────────────────────────────────────
  static const Color white        = Color(0xFFFFFFFF);
  static const Color surfaceGray  = Color(0xFFF8F9FC);
  static const Color inputFill    = Color(0xFFF2F5FA);
  static const Color inputBorder  = Color(0xFFDDE3EE);
  static const Color divider      = Color(0xFFE8ECF4);

  // ── Palet Status ──────────────────────────────────────────────────────────
  static const Color errorRed     = Color(0xFFD32F2F);
  static const Color errorLight   = Color(0xFFFFEBEE);
  static const Color successGreen = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warningAmber = Color(0xFFF57F17);
  static const Color warningLight = Color(0xFFFFF8E1);

  // ── Palet Role ────────────────────────────────────────────────────────────
  static const Color adminBlue    = Color(0xFF1565C0); // Kartu Admin
  static const Color customerTeal = Color(0xFF00695C); // Kartu Customer

  // ── Teks ──────────────────────────────────────────────────────────────────
  static const Color textDark     = Color(0xFF1A202C);
  static const Color textMedium   = Color(0xFF4A5568);
  static const Color textLight    = Color(0xFF718096);
  static const Color textHint     = Color(0xFFA0AEC0);
  static const Color textOnDark   = Color(0xFFFFFFFF);
  static const Color textOnDarkSub= Color(0xBFFFFFFF); // 75% white
}

// =============================================================================
// 2. TIPOGRAFI (AppTextStyles)
// =============================================================================
abstract final class AppTextStyles {
  // ── Heading ────────────────────────────────────────────────────────────────
  static const TextStyle h1 = TextStyle(
    fontSize: 28, fontWeight: FontWeight.bold,
    color: AppColors.textOnDark, letterSpacing: 0.3, height: 1.3,
  );
  static const TextStyle h2 = TextStyle(
    fontSize: 22, fontWeight: FontWeight.bold,
    color: AppColors.textDark, letterSpacing: 0.2, height: 1.35,
  );
  static const TextStyle h3 = TextStyle(
    fontSize: 18, fontWeight: FontWeight.w600,
    color: AppColors.textDark, height: 1.4,
  );

  // ── Body ───────────────────────────────────────────────────────────────────
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w400,
    color: AppColors.textDark, height: 1.5,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textMedium, height: 1.5,
  );
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400,
    color: AppColors.textLight, height: 1.5,
  );

  // ── Label & Caption ────────────────────────────────────────────────────────
  static const TextStyle labelMedium = TextStyle(
    fontSize: 13, fontWeight: FontWeight.w600,
    color: AppColors.textDark, letterSpacing: 0.1,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w400,
    color: AppColors.textLight, height: 1.4,
  );

  // ── Tombol ─────────────────────────────────────────────────────────────────
  static const TextStyle buttonLarge = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w600,
    color: AppColors.white, letterSpacing: 0.4,
  );
  static const TextStyle buttonMedium = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w600,
    color: AppColors.textDark, letterSpacing: 0.2,
  );
}

// =============================================================================
// 3. DEKORASI BOX (AppDecorations)
// =============================================================================
abstract final class AppDecorations {

  // ── Kartu Putih Premium ───────────────────────────────────────────────────
  // Digunakan untuk: form login, kartu info, modal
  // Ciri: putih solid, sudut 24dp, shadow berlapis untuk kesan "melayang"
  static BoxDecoration get premiumCard => BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      // Shadow utama (kedalaman)
      BoxShadow(
        color: Colors.black.withOpacity(0.22),
        blurRadius: 32,
        spreadRadius: 0,
        offset: const Offset(0, 14),
      ),
      // Shadow sekunder (tepi halus)
      BoxShadow(
        color: Colors.black.withOpacity(0.08),
        blurRadius: 8,
        spreadRadius: 0,
        offset: const Offset(0, 2),
      ),
    ],
  );

  // ── Kartu Dashboard Role (Admin / Customer) ────────────────────────────────
  // Menerima warna sebagai parameter agar bisa dipakai untuk Admin (biru)
  // maupun Customer (teal) sekaligus.
  static BoxDecoration dashboardCard(Color color) => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color,
        color.withBlue((color.blue + 30).clamp(0, 255)),
      ],
    ),
    borderRadius: BorderRadius.circular(18),
    boxShadow: [
      BoxShadow(
        color: color.withOpacity(0.42),
        blurRadius: 20,
        spreadRadius: 0,
        offset: const Offset(0, 8),
      ),
    ],
  );

  // ── Banner Error (merah) ──────────────────────────────────────────────────
  static BoxDecoration get errorBanner => BoxDecoration(
    color: AppColors.errorLight,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.errorRed.withOpacity(0.35), width: 1),
  );

  // ── Banner Sukses (hijau) ─────────────────────────────────────────────────
  static BoxDecoration get successBanner => BoxDecoration(
    color: AppColors.successLight,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.successGreen.withOpacity(0.35), width: 1),
  );

  // ── Container Dalam Kartu (abu sangat muda) ───────────────────────────────
  static BoxDecoration get innerCard => BoxDecoration(
    color: AppColors.surfaceGray,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: AppColors.divider, width: 1),
  );

  // ── Lingkaran Icon ────────────────────────────────────────────────────────
  static BoxDecoration iconCircle(Color color) => BoxDecoration(
    color: color.withOpacity(0.12),
    shape: BoxShape.circle,
  );
}

// =============================================================================
// 4. DEKORASI INPUT FIELD (AppInputDecoration)
// =============================================================================
abstract final class AppInputDecoration {

  // ── Field Standar ─────────────────────────────────────────────────────────
  // Gunakan hasError: true saat validasi gagal untuk tampilkan border merah.
  static InputDecoration standard({
    required String hint,
    required Widget prefixIcon,
    Widget?  suffixIcon,
    bool     hasError  = false,
    String?  errorText,
  }) {
    return InputDecoration(
      hintText      : hint,
      hintStyle     : const TextStyle(color: AppColors.textHint, fontSize: 14),
      prefixIcon    : prefixIcon,
      suffixIcon    : suffixIcon,
      errorText     : errorText,
      errorMaxLines : 2,
      errorStyle    : const TextStyle(
        color      : AppColors.errorRed,
        fontSize   : 11.5,
        fontWeight : FontWeight.w500,
        height     : 1.3,
      ),
      // Border normal
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: hasError ? AppColors.errorRed : AppColors.inputBorder,
          width: hasError ? 1.5 : 1.0,
        ),
      ),
      // Border saat field aktif/fokus
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: hasError ? AppColors.errorRed : AppColors.primaryBlue,
          width: 2.0,
        ),
      ),
      // Border saat ada error (sebelum fokus)
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.errorRed, width: 1.5),
      ),
      // Border saat ada error (setelah fokus)
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.errorRed, width: 2.0),
      ),
      filled   : true,
      fillColor: hasError ? const Color(0xFFFFF0F0) : AppColors.inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      isDense  : false,
    );
  }
}

// =============================================================================
// 5. GLOBAL ThemeData — gunakan di GetMaterialApp(theme: AppTheme.light)
// =============================================================================
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3      : true,

    colorScheme       : ColorScheme.fromSeed(
      seedColor       : AppColors.primaryBlue,
      primary         : AppColors.primaryBlue,
      surface         : AppColors.white,
      error           : AppColors.errorRed,
    ),
    scaffoldBackgroundColor : AppColors.deepNavy,
    appBarTheme: const AppBarTheme(
      backgroundColor  : Colors.transparent,
      foregroundColor  : AppColors.white,
      elevation        : 0,
      centerTitle      : true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor          : Colors.transparent,
        statusBarIconBrightness : Brightness.light,
      ),
      titleTextStyle: TextStyle(
        fontSize   : 18,
        fontWeight : FontWeight.w600,
        color      : AppColors.white,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
        elevation       : 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
  );
}

// =============================================================================
// 6. WIDGET: AppBackground
// Membungkus screen dengan gambar air penuh layar + overlay navy gelap.
// Gunakan ini sebagai root di setiap screen bertema "laut".
// =============================================================================
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget child;
  final bool   resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Status bar transparan dengan ikon putih
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor           : AppColors.deepNavy,
        resizeToAvoidBottomInset  : resizeToAvoidBottomInset,
        body: Stack(
          children: [
            // ── Layer 1: Gambar background air (full screen) ──────────────
            Positioned.fill(
              child: Image.asset(
                'assets/images/bg_water.png',
                fit: BoxFit.cover,
                // Fallback jika aset belum ada saat pengujian
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin   : Alignment.topCenter,
                      end     : Alignment.bottomCenter,
                      colors  : [Color(0xFF0D2347), Color(0xFF081428)],
                    ),
                  ),
                ),
              ),
            ),

            // ── Layer 2: Gradient overlay navy ────────────────────────────
            // Membuat latar tampak lebih dalam dan teks lebih terbaca
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin  : Alignment.topCenter,
                    end    : Alignment.bottomCenter,
                    colors : [
                      AppColors.deepNavy.withOpacity(0.60),
                      AppColors.darkNavy.withOpacity(0.82),
                      AppColors.deepNavy.withOpacity(0.95),
                    ],
                    stops  : const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),

            // ── Layer 3: Konten utama (child) ─────────────────────────────
            SafeArea(child: child),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 7. WIDGET: AppPrimaryButton
// Tombol biru utama yang mendukung state loading & disabled.
// =============================================================================
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading      = false,
    this.icon,
    this.backgroundColor,
    this.height         = 52.0,
  });

  final String          label;
  final VoidCallback?   onPressed;
  final bool            isLoading;
  final IconData?       icon;
  final Color?          backgroundColor;
  final double          height;

  @override
  Widget build(BuildContext context) {
    final Color bg = backgroundColor ?? AppColors.primaryBlue;

    return SizedBox(
      width : double.infinity,
      height: height,
      child : ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor        : bg,
          foregroundColor        : AppColors.white,
          disabledBackgroundColor: bg.withOpacity(0.55),
          disabledForegroundColor: AppColors.white.withOpacity(0.7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation   : isLoading ? 0 : 5,
          shadowColor : bg.withOpacity(0.45),
          padding     : EdgeInsets.zero,
        ),
        child: isLoading
            ? const SizedBox(
                width : 22,
                height: 22,
                child : CircularProgressIndicator(
                  color      : AppColors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize     : MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(label, style: AppTextStyles.buttonLarge),
                ],
              ),
      ),
    );
  }
}

// =============================================================================
// 8. WIDGET: AppFieldLabel
// Label kecil di atas setiap input field — konsisten di semua form.
// =============================================================================
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize  : 13,
          fontWeight: FontWeight.w600,
          color     : AppColors.textDark,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

// =============================================================================
// 9. WIDGET: AppDividerWithText
// Garis pemisah dengan teks di tengah — "atau login dengan"
// =============================================================================
class AppDividerWithText extends StatelessWidget {
  const AppDividerWithText(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(color: AppColors.inputBorder, thickness: 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            text,
            style: const TextStyle(
              fontSize : 12,
              color    : AppColors.textLight,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Expanded(
          child: Divider(color: AppColors.inputBorder, thickness: 1),
        ),
      ],
    );
  }
}