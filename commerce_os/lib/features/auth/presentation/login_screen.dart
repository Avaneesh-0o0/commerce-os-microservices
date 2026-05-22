/// CommerceOS — Premium Login Screen
/// Split-screen desktop layout with cinematic left panel + compact right form.
/// Responsive: Desktop=split, Tablet=hybrid, Mobile=stacked.
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_animations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/providers/global_providers.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/cyber_button.dart';
import '../../../shared/widgets/neon_input_field.dart';
import 'package:dio/dio.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  bool _rememberMe = true;

  late AnimationController _particleCtrl;
  late AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _particleCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 20),
    )..repeat();
    _glowCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _particleCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.post(ApiConstants.login, data: {
        'email': _emailCtrl.text.trim(),
        'password': _passCtrl.text,
      });
      final data = res.data as Map<String, dynamic>;
      final store = ref.read(secureStorageProvider);
      await store.saveTokens(
        accessToken: data['accessToken'] ?? data['access_token'] ?? '',
        refreshToken: data['refreshToken'] ?? data['refresh_token'] ?? '',
      );
      final role = data['role'] as String? ?? 'user';
      await store.saveUserRole(role);
      ref.read(authStatusProvider.notifier).state = AuthStatus.authenticated;
      ref.read(userRoleProvider.notifier).state = role;
      if (mounted) context.go(AppRoutes.home);
    } on DioException catch (e) {
      setState(() => _error = ApiException.fromDioException(e).message);
    } catch (_) {
      setState(() => _error = 'An unexpected error occurred.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Breakpoints ──
  bool _isDesktop(double w) => w >= 1024;
  bool _isTablet(double w) => w >= 600 && w < 1024;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = _isDesktop(size.width);
    final isTablet = _isTablet(size.width);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Global background
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
              opacity: AlwaysStoppedAnimation(isDesktop ? 0.25 : 0.35),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withValues(alpha: 0.3),
                    AppColors.background.withValues(alpha: 0.7),
                    AppColors.background.withValues(alpha: 0.95),
                  ],
                ),
              ),
            ),
          ),
          // Glow behind everything
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _glowCtrl,
              builder: (_, __) => Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.5, 0),
                    radius: 1.5,
                    colors: [
                      AppColors.cyan.withValues(alpha: 0.05 + _glowCtrl.value * 0.02),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Particles
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleCtrl,
              builder: (_, __) => CustomPaint(
                painter: _ParticlePainter(_particleCtrl.value),
              ),
            ),
          ),
          // Main content
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: isDesktop
                    ? _buildDesktopLayout(size)
                    : isTablet
                        ? _buildTabletLayout(size)
                        : _buildMobileLayout(size),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // DESKTOP: Split-screen (55% visual | 45% form)
  // ═══════════════════════════════════════════════
  Widget _buildDesktopLayout(Size size) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          // ── LEFT VISUAL PANEL (55%) ──
          Expanded(
            flex: 55,
            child: _buildVisualPanel(size),
          ),
          const SizedBox(width: 48),
          // ── RIGHT AUTH PANEL (45%) ──
          Expanded(
            flex: 45,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildFormHeader(large: false),
                      const SizedBox(height: AppSpacing.xl),
                      _buildGlassLoginCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // TABLET: Hybrid layout
  // ═══════════════════════════════════════════════
  Widget _buildTabletLayout(Size size) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: Column(
        children: [
          _buildCompactVisualHeader(size),
          const SizedBox(height: AppSpacing.xl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: _buildGlassLoginCard(),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // MOBILE: Stacked vertical
  // ═══════════════════════════════════════════════
  Widget _buildMobileLayout(Size size) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.lg),
          _buildMobileLogo(),
          const SizedBox(height: AppSpacing.md),
          _buildFormHeader(large: false),
          const SizedBox(height: AppSpacing.lg),
          _buildGlassLoginCard(),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // LEFT VISUAL PANEL (Desktop only)
  // ═══════════════════════════════════════════════
  Widget _buildVisualPanel(Size size) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl * 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withValues(alpha: 0.1),
            blurRadius: 60,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl * 1.5),
        child: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: Image.asset(
                'assets/images/background.png',
                fit: BoxFit.cover,
                opacity: const AlwaysStoppedAnimation(0.8),
              ),
            ),
            // Dark overlay for readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      AppColors.background.withValues(alpha: 0.3),
                      AppColors.background.withValues(alpha: 0.6),
                      AppColors.background.withValues(alpha: 0.95),
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),
            ),
            // Glow orbs
            Positioned(
              top: -100, left: -100,
              child: AnimatedBuilder(
                animation: _glowCtrl,
                builder: (_, __) => Transform.translate(
                  offset: Offset(_glowCtrl.value * 30, _glowCtrl.value * 20),
                  child: Container(
                    width: 400, height: 400,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        AppColors.cyan.withValues(alpha: 0.15 + _glowCtrl.value * 0.05),
                        Colors.transparent,
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0, right: -50,
              child: AnimatedBuilder(
                animation: _glowCtrl,
                builder: (_, __) => Transform.translate(
                  offset: Offset(-_glowCtrl.value * 30, -_glowCtrl.value * 30),
                  child: Container(
                    width: 300, height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        AppColors.purple.withValues(alpha: 0.15 + _glowCtrl.value * 0.05),
                        Colors.transparent,
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            // Anime boy character with floating effect
            Positioned(
              bottom: -40, right: -60,
              child: Image.asset(
                'assets/images/boy.png',
                height: size.height * 0.85,
                fit: BoxFit.contain,
                opacity: const AlwaysStoppedAnimation(0.95),
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                .moveY(begin: 0, end: -15, duration: 4.seconds, curve: Curves.easeInOutSine),
            // Gradient fade at the bottom to blend character
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      AppColors.background,
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.5],
                  ),
                ),
              ),
            ),
            // Branding content
            Positioned(
              left: 48, top: 48,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cyan.withValues(alpha: 0.3), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.cyan.withValues(alpha: 0.4),
                          blurRadius: 20,
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/logoec.png',
                      width: 40, height: 40,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text('CommerceOS', style: GoogleFonts.orbitron(
                    fontSize: 20, fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary, letterSpacing: 2.0,
                  )),
                ],
              ).animate().fadeIn(duration: AppAnimations.slow),
            ),
            // Hero text + feature highlights
            Positioned(
              left: 48, bottom: 64, right: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cyan.withValues(alpha: 0.3)),
                    ),
                    child: Text('SYSTEM ONLINE', style: GoogleFonts.orbitron(
                      fontSize: 12, color: AppColors.cyan, fontWeight: FontWeight.w700, letterSpacing: 1.5,
                    )),
                  ).animate().fadeIn(delay: 200.ms, duration: AppAnimations.slow),
                  const SizedBox(height: 24),
                  Text(
                    'The Future of\nCommerce.',
                    style: GoogleFonts.inter(
                      fontSize: 56, fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary, height: 1.05,
                      letterSpacing: -1.5,
                    ),
                  ).animate().fadeIn(delay: 300.ms, duration: AppAnimations.slow)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 16),
                  Text(
                    'Access your command center and manage\nyour commerce infrastructure seamlessly.',
                    style: GoogleFonts.inter(
                      fontSize: 18, color: AppColors.textSecondary, height: 1.5,
                    ),
                  ).animate().fadeIn(delay: 500.ms, duration: AppAnimations.slow),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Compact visual header for tablet ──
  Widget _buildCompactVisualHeader(Size size) {
    return Column(
      children: [
        _buildMobileLogo(),
        const SizedBox(height: AppSpacing.md),
        _buildFormHeader(large: true),
      ],
    );
  }

  // ── Mobile logo ──
  Widget _buildMobileLogo() {
    return AnimatedBuilder(
      animation: _glowCtrl,
      builder: (_, __) {
        final g = 0.2 + _glowCtrl.value * 0.12;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cyan.withValues(alpha: 0.3), width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColors.cyan.withValues(alpha: g * 0.6),
                blurRadius: 30 + _glowCtrl.value * 15,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/logoec.png',
            width: 48, height: 48,
            fit: BoxFit.contain,
          ),
        );
      },
    ).animate()
        .fadeIn(duration: AppAnimations.splash, curve: AppAnimations.entranceCurve)
        .scale(begin: const Offset(0.7, 0.7), end: const Offset(1.0, 1.0),
            duration: AppAnimations.splash, curve: AppAnimations.entranceCurve);
  }

  // ── Form header (used on right panel + mobile) ──
  Widget _buildFormHeader({required bool large}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Welcome Back', style: GoogleFonts.inter(
          fontSize: large ? 36 : 32, fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          letterSpacing: -1,
        )).animate().fadeIn(delay: 200.ms, duration: AppAnimations.slow),
        const SizedBox(height: 8),
        Text('Sign in to continue to CommerceOS', style: GoogleFonts.inter(
          fontSize: 16, color: AppColors.textSecondary,
        )).animate().fadeIn(delay: 350.ms, duration: AppAnimations.slow),
      ],
    );
  }

  // ═══════════════════════════════════════════════
  // GLASSMORPHIC LOGIN CARD (compact, max 480px)
  // ═══════════════════════════════════════════════
  Widget _buildGlassLoginCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withValues(alpha: 0.08),
            blurRadius: 40, spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 30, spreadRadius: -5,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xl * 1.2),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.6),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.surface.withValues(alpha: 0.4),
                  AppColors.background.withValues(alpha: 0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(color: AppColors.cyan.withValues(alpha: 0.15), width: 1),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Error ──
                  if (_error != null) _buildErrorBanner(),

                  // ── Email ──
                  NeonInputField(
                    controller: _emailCtrl,
                    hintText: 'Email address',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email is required';
                      if (!v.contains('@')) return 'Enter a valid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ── Password ──
                  NeonInputField(
                    controller: _passCtrl,
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscure,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: AppColors.textMuted, size: AppSpacing.iconMd,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password is required';
                      if (v.length < 6) return 'Min 6 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // ── Remember + Forgot ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        SizedBox(
                          width: 18, height: 18,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (v) => setState(() => _rememberMe = v ?? false),
                            activeColor: AppColors.cyan,
                            side: const BorderSide(color: AppColors.textMuted, width: 1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text('Remember me', style: GoogleFonts.inter(
                          fontSize: 12, color: AppColors.textSecondary,
                        )),
                      ]),
                      GestureDetector(
                        onTap: () {},
                        child: Text('Forgot password?', style: GoogleFonts.inter(
                          fontSize: 12, color: AppColors.cyan, fontWeight: FontWeight.w500,
                        )),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Sign In ──
                  CyberButton(
                    label: 'Sign In',
                    isLoading: _loading,
                    onPressed: _login,
                    icon: Icons.login_rounded,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Divider ──
                  Row(children: [
                    Expanded(child: Container(height: 0.5, color: AppColors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Text('OR CONTINUE WITH', style: GoogleFonts.inter(
                        fontSize: 10, color: AppColors.textMuted, letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      )),
                    ),
                    Expanded(child: Container(height: 0.5, color: AppColors.border)),
                  ]),
                  const SizedBox(height: AppSpacing.md),

                  // ── Social row ──
                  _buildSocialRow(),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Sign Up Link ──
                  Center(
                    child: GestureDetector(
                      onTap: () => context.push(AppRoutes.register),
                      child: RichText(
                        text: TextSpan(
                          text: "Don't have an account? ",
                          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                          children: [
                            TextSpan(
                              text: 'Sign Up',
                              style: GoogleFonts.inter(
                                fontSize: 13, color: AppColors.cyan, fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate()
        .fadeIn(delay: 400.ms, duration: AppAnimations.slow, curve: AppAnimations.entranceCurve)
        .slideY(begin: 0.04, end: 0);
  }

  // ── Social Login Row ──
  Widget _buildSocialRow() {
    return Row(
      children: [
        _socialBtn(Icons.g_mobiledata_rounded, 'Google'),
        const SizedBox(width: AppSpacing.sm),
        _socialBtn(Icons.code_rounded, 'GitHub'),
        const SizedBox(width: AppSpacing.sm),
        _socialBtn(Icons.window_rounded, 'Microsoft'),
      ],
    );
  }

  Widget _socialBtn(IconData icon, String label) {
    return Expanded(
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.glassHighlight,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border, width: 0.8),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            onTap: () {},
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(label, style: GoogleFonts.inter(
                  fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500,
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(_error!, style: AppTypography.bodySmall.copyWith(color: AppColors.error)),
        ),
      ]),
    ).animate()
        .fadeIn(duration: AppAnimations.fast)
        .shakeX(amount: 4, duration: AppAnimations.normal);
  }
}

// ═══════════════════════════════════════
// PARTICLE PAINTER
// ═══════════════════════════════════════
class _ParticlePainter extends CustomPainter {
  final double progress;
  _ParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(42);
    final paint = Paint();
    for (int i = 0; i < 30; i++) {
      final bx = rng.nextDouble() * size.width;
      final by = rng.nextDouble() * size.height;
      final speed = 0.15 + rng.nextDouble() * 0.5;
      final ps = 0.6 + rng.nextDouble() * 1.4;
      final y = (by - (progress * speed * size.height)) % size.height;
      final x = bx + sin((progress * 2 * pi) + i) * 10;
      final a = 0.08 + rng.nextDouble() * 0.15;
      paint.color = i % 3 != 0
          ? AppColors.cyan.withValues(alpha: a)
          : AppColors.purple.withValues(alpha: a);
      canvas.drawCircle(Offset(x, y), ps, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
