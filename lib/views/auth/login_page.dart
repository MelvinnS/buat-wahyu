// =============================================================================
// FILE : lib/views/auth/login_page.dart
//
// Single Gate Login — API backend asli + auto-routing role ke AdminShell /
// CustomerShell (bottom navigation aktif).
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ukl_pdam/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ukl_pdam/utils/theme/app_theme.dart';
import 'package:ukl_pdam/views/auth/register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  static const Color _navyDark   = Color(0xFF0D2137);
  static const Color _navyMid    = Color(0xFF0E3A6E);
  static const Color _navyDeep   = Color(0xFF001F54);
  static const Color _navyBright = Color(0xFF0D47A1);

  final _formKey = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();

  late final AuthController _auth;
  late final AnimationController _bannerAnim;
  late final Animation<double> _bannerFade;

  bool _obscurePassword = true;
  bool _rememberMe      = false;

  @override
  void initState() {
    super.initState();
    _auth = Get.put(AuthController());

    _bannerAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _bannerFade = CurvedAnimation(parent: _bannerAnim, curve: Curves.easeOut);

    ever(_auth.errorMessage, (String msg) {
      if (msg.isNotEmpty) {
        _bannerAnim.forward(from: 0);
      } else {
        _bannerAnim.reverse();
      }
    });
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _bannerAnim.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    FocusScope.of(context).unfocus();
    _auth.dismissError();

    if (!_formKey.currentState!.validate()) {
      _auth.errorMessage.value = 'Harap lengkapi email dan password.';
      return;
    }

    await _auth.login(
      username: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            _buildPremiumBackground(),
            SafeArea(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 44),
                      _buildLogoSection(),
                      const SizedBox(height: 28),
                      _buildLoginCard(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_navyDeep, _navyBright, _navyMid, _navyDark],
          stops: [0.0, 0.35, 0.72, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -50, right: -25, child: _glowCircle(150, 0.08)),
          Positioned(top: 100, left: -30, child: _glowCircle(100, 0.06)),
          Positioned(bottom: 80, right: 30, child: _glowCircle(70, 0.07)),
        ],
      ),
    );
  }

  Widget _glowCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  Widget _buildLogoSection() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.22)),
          ),
          child: Image.asset(
            'assets/images/pdam_profile_bg.png',
            height: 72,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.water_drop_rounded,
              size: 52,
              color: AppColors.cyanAccent,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Selamat Datang!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Single Gate Login — akses otomatis\nsesuai peran akun dari server',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(0.75),
            fontSize: 14,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      decoration: AppDecorations.premiumCard.copyWith(
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masuk ke Akun',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Gunakan email/username dan password terdaftar',
            style: TextStyle(fontSize: 12.5, color: AppColors.textLight),
          ),
          const SizedBox(height: 20),
          _buildErrorBanner(),
          const AppFieldLabel('Email / Username'),
          _buildEmailField(),
          const SizedBox(height: 16),
          const AppFieldLabel('Password'),
          _buildPasswordField(),
          const SizedBox(height: 12),
          _buildRememberMeRow(),
          const SizedBox(height: 24),
          Obx(
            () => AppPrimaryButton(
              label: 'Login',
              icon: Icons.lock_outline_rounded,
              onPressed: _onLoginPressed,
              isLoading: _auth.isLoading.value,
            ),
          ),
          const SizedBox(height: 20),
          _buildRegisterLink(),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Obx(() {
      final String msg = _auth.errorMessage.value;
      if (msg.isEmpty) return const SizedBox.shrink();

      return FadeTransition(
        opacity: _bannerFade,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            decoration: AppDecorations.errorBanner,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.cancel_rounded, color: AppColors.errorRed, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    msg,
                    style: const TextStyle(
                      color: AppColors.errorRed,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _auth.dismissError,
                  child: const Icon(
                    Icons.close_rounded,
                    color: AppColors.errorRed,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildEmailField() {
    return Obx(() {
      final String err = _auth.usernameFieldError.value;
      final bool hasErr = err.isNotEmpty;

      return TextFormField(
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        style: const TextStyle(fontSize: 15, color: AppColors.textDark),
        onChanged: (_) => _auth.clearFieldError('username'),
        decoration: AppInputDecoration.standard(
          hint: 'Masukkan email atau username',
          prefixIcon: Icon(
            Icons.email_outlined,
            color: hasErr ? AppColors.errorRed : AppColors.primaryBlue,
            size: 22,
          ),
          hasError: hasErr,
          errorText: hasErr ? err : null,
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) {
            return 'Email/username wajib diisi';
          }
          return null;
        },
      );
    });
  }

  Widget _buildPasswordField() {
    return Obx(() {
      final String err = _auth.passwordFieldError.value;
      final bool hasErr = err.isNotEmpty;

      return TextFormField(
        controller: _passwordCtrl,
        obscureText: _obscurePassword,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _onLoginPressed(),
        style: const TextStyle(fontSize: 15, color: AppColors.textDark),
        onChanged: (_) => _auth.clearFieldError('password'),
        decoration: AppInputDecoration.standard(
          hint: 'Masukkan password',
          prefixIcon: Icon(
            Icons.lock_outline_rounded,
            color: hasErr ? AppColors.errorRed : AppColors.primaryBlue,
            size: 22,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.textLight,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
          hasError: hasErr,
          errorText: hasErr ? err : null,
        ),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Password wajib diisi';
          return null;
        },
      );
    });
  }

  Widget _buildRememberMeRow() {
    return Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: _rememberMe,
            onChanged: (v) => setState(() => _rememberMe = v ?? false),
            activeColor: AppColors.primaryBlue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'Remember Me',
          style: TextStyle(fontSize: 13, color: AppColors.textMedium),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Fitur lupa password segera hadir.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          child: const Text(
            'Lupa Password?',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterLink() {
    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterPage()),
          );
        },
        child: RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(fontSize: 13.5, color: AppColors.textMedium),
            children: [
              TextSpan(text: 'Belum punya akun?  '),
              TextSpan(
                text: 'Daftar di sini',
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
