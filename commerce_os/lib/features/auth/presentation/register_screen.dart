/// CommerceOS — Premium Register Screen
/// Split-screen desktop layout matching login aesthetic.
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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _error;
  bool _agreeTerms = false;
  double _passStrength = 0.0;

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
    _passCtrl.addListener(_calcPassStrength);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _particleCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  void _calcPassStrength() {
    final p = _passCtrl.text;
    double s = 0.0;
    if (p.length >= 6) s += 0.2;
    if (p.length >= 8) s += 0.15;
    if (p.length >= 12) s += 0.15;
    if (RegExp(r'[A-Z]').hasMatch(p)) s += 0.15;
    if (RegExp(r'[0-9]').hasMatch(p)) s += 0.15;
    if (RegExp(r'[!@#\$%\^\&\*\(\)\-\_=\+]').hasMatch(p)) s += 0.2;
    setState(() => _passStrength = s.clamp(0.0, 1.0));
  }

  Color get _strengthColor {
    if (_passStrength < 0.35) return AppColors.error;
    if (_passStrength < 0.7) return AppColors.warning;
    return AppColors.success;
  }

  String get _strengthLabel {
    if (_passStrength < 0.35) return 'Weak';
    if (_passStrength < 0.7) return 'Medium';
    return 'Strong';
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeTerms) {
      setState(() => _error = 'Please agree to terms.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.post(ApiConstants.register, data: {
        'name': _nameCtrl.text.trim(),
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
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _glowCtrl,
              builder: (_, __) => Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.5, 0),
                    radius: 1.5,
                    colors: [
                      AppColors.purple.withValues(alpha: 0.05 + _glowCtrl.value * 0.02),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleCtrl,
              builder: (_, __) => CustomPaint(
                painter: _RegParticlePainter(_particleCtrl.value),
              ),
            ),
          ),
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
  // DESKTOP: Split-screen
  // ═══════════════════════════════════════════════
  Widget _buildDesktopLayout(Size size) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          Expanded(flex: 55, child: _buildVisualPanel(size)),
          const SizedBox(width: 48),
          Expanded(
            flex: 45,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildFormHeader(large: false),
                      const SizedBox(height: AppSpacing.lg),
                      _buildGlassRegisterCard(),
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

  Widget _buildTabletLayout(Size size) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: Column(
        children: [
          _buildMobileLogo(),
          const SizedBox(height: AppSpacing.md),
          _buildFormHeader(large: true),
          const SizedBox(height: AppSpacing.xl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _buildGlassRegisterCard(),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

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
          _buildGlassRegisterCard(),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // LEFT VISUAL PANEL
  // ═══════════════════════════════════════════════
  Widget _buildVisualPanel(Size size) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl * 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.1),
            blurRadius: 60,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl * 1.5),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/background.png',
                fit: BoxFit.cover,
                opacity: const AlwaysStoppedAnimation(0.5),
              ),
            ),
            // Base shadow layer
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.background.withValues(alpha: 0.2),
                      AppColors.background.withValues(alpha: 0.8),
                      AppColors.background.withValues(alpha: 1.0),
                    ],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                ),
              ),
            ),
            // Depth lighting and fog
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, 0.8),
                    radius: 1.2,
                    colors: [
                      AppColors.purple.withValues(alpha: 0.25),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Subtle top fog
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.background.withValues(alpha: 0.8),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.4],
                  ),
                ),
              ),
            ),
            // Glow orbs
            Positioned(
              top: -100, right: -100,
              child: AnimatedBuilder(
                animation: _glowCtrl,
                builder: (_, __) => Transform.translate(
                  offset: Offset(-_glowCtrl.value * 30, _glowCtrl.value * 20),
                  child: Container(
                    width: 400, height: 400,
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
            Positioned(
              bottom: 0, left: -50,
              child: AnimatedBuilder(
                animation: _glowCtrl,
                builder: (_, __) => Transform.translate(
                  offset: Offset(_glowCtrl.value * 30, -_glowCtrl.value * 30),
                  child: Container(
                    width: 300, height: 300,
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
            // Character
            Positioned(
              bottom: -20, left: -40,
              child: Image.asset(
                'assets/images/boy.png',
                height: size.height * 0.85,
                fit: BoxFit.contain,
                opacity: const AlwaysStoppedAnimation(0.95),
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                .moveY(begin: 0, end: -15, duration: 4.seconds, curve: Curves.easeInOutSine),
            // Layered fog / depth gradient at the bottom
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      AppColors.background,
                      AppColors.background.withValues(alpha: 0.8),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.2, 0.6],
                  ),
                ),
              ),
            ),
            // Branding
            Positioned(
              left: 48, top: 48,
              child: Row(
                children: [
                   Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.purple.withValues(alpha: 0.3), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.purple.withValues(alpha: 0.4),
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
            // Hero text
            Positioned(
              left: 48, bottom: 64, right: 80, // Moved lower-left to avoid character focal areas
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.purple.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.purple.withValues(alpha: 0.4)),
                    ),
                    child: Text('NEW REGISTRATION', style: GoogleFonts.orbitron(
                      fontSize: 12, color: AppColors.purple, fontWeight: FontWeight.w700, letterSpacing: 1.5,
                    )),
                  ).animate().fadeIn(delay: 200.ms, duration: AppAnimations.slow),
                  const SizedBox(height: 32), // Increased spacing
                  SizedBox(
                    width: 400,
                    child: Text(
                      'Create Your\nAccount',
                      style: GoogleFonts.inter(
                        fontSize: 56, fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary, height: 1.05,
                        letterSpacing: -1.5,
                      ),
                    ).animate().fadeIn(delay: 300.ms, duration: AppAnimations.slow)
                        .slideY(begin: 0.05, end: 0),
                  ),
                  const SizedBox(height: 24), // Increased spacing
                  SizedBox(
                    width: 380,
                    child: Text(
                      'Join the future of commerce infrastructure and unlock advanced management tools.',
                      style: GoogleFonts.inter(
                        fontSize: 18, color: AppColors.textSecondary, height: 1.5,
                      ),
                    ).animate().fadeIn(delay: 500.ms, duration: AppAnimations.slow),
                  ),
                  const SizedBox(height: 40), // Increased spacing
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _featureChip(Icons.speed_outlined, 'Built for speed', 500),
                      _featureChip(Icons.business_outlined, 'Enterprise ready', 600),
                      _featureChip(Icons.verified_outlined, 'Secure by design', 700),
                      _featureChip(Icons.all_inclusive_outlined, 'Scalable for tomorrow', 800),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureChip(IconData icon, String label, int delayMs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.purple.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.purple),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.inter(
            fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w600,
          )),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delayMs), duration: AppAnimations.slow)
        .slideX(begin: -0.06, end: 0);
  }

  Widget _buildMobileLogo() {
    return AnimatedBuilder(
      animation: _glowCtrl,
      builder: (_, __) {
        final g = 0.2 + _glowCtrl.value * 0.12;
        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withValues(alpha: g * 0.3),
                blurRadius: 30 + _glowCtrl.value * 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/logoec.png',
              width: 56, height: 56, fit: BoxFit.contain,
            ),
          ),
        );
      },
    ).animate()
        .fadeIn(duration: AppAnimations.splash, curve: AppAnimations.entranceCurve)
        .scale(begin: const Offset(0.7, 0.7), end: const Offset(1.0, 1.0),
            duration: AppAnimations.splash, curve: AppAnimations.entranceCurve);
  }

  Widget _buildFormHeader({required bool large}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Create Account', style: GoogleFonts.inter(
          fontSize: large ? 32 : 28, fontWeight: FontWeight.w800,
          color: AppColors.textPrimary, letterSpacing: -0.5,
        )).animate().fadeIn(delay: 200.ms, duration: AppAnimations.slow),
        const SizedBox(height: 8),
        Text('Start your journey with CommerceOS', style: GoogleFonts.inter(
          fontSize: 15, color: AppColors.textSecondary,
        )).animate().fadeIn(delay: 350.ms, duration: AppAnimations.slow),
      ],
    );
  }

  // ═══════════════════════════════════════════════
  // GLASSMORPHIC REGISTER CARD
  // ═══════════════════════════════════════════════
  Widget _buildGlassRegisterCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.08),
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
          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.xl * 1.2),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.surface.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(color: AppColors.purple.withValues(alpha: 0.25), width: 1),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_error != null) _buildErrorBanner(),

                  // ── Name + Email side-by-side on desktop ──
                  LayoutBuilder(builder: (ctx, constraints) {
                    if (constraints.maxWidth > 420) {
                      return Row(
                        children: [
                          Expanded(child: NeonInputField(
                            controller: _nameCtrl,
                            hintText: 'Full name',
                            prefixIcon: Icons.person_outline_rounded,
                            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          )),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: NeonInputField(
                            controller: _emailCtrl,
                            hintText: 'Email address',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Required';
                              if (!v.contains('@')) return 'Invalid email';
                              return null;
                            },
                          )),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        NeonInputField(
                          controller: _nameCtrl,
                          hintText: 'Full name',
                          prefixIcon: Icons.person_outline_rounded,
                          validator: (v) => v == null || v.isEmpty ? 'Name required' : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        NeonInputField(
                          controller: _emailCtrl,
                          hintText: 'Email address',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Email required';
                            if (!v.contains('@')) return 'Invalid email';
                            return null;
                          },
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: AppSpacing.md),

                  // ── Password ──
                  NeonInputField(
                    controller: _passCtrl,
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePass,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: AppColors.textMuted, size: AppSpacing.iconMd,
                      ),
                      onPressed: () => setState(() => _obscurePass = !_obscurePass),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password required';
                      if (v.length < 6) return 'Min 6 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // ── Confirm Password ──
                  NeonInputField(
                    controller: _confirmCtrl,
                    hintText: 'Confirm password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscureConfirm,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: AppColors.textMuted, size: AppSpacing.iconMd,
                      ),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Confirm password';
                      if (v != _passCtrl.text) return 'Passwords don\'t match';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // ── Password strength requirements ──
                  if (_passCtrl.text.isNotEmpty) _buildPassStrengthRow(),
                  const SizedBox(height: AppSpacing.md),

                  // ── Terms ──
                  Row(children: [
                    SizedBox(
                      width: 18, height: 18,
                      child: Checkbox(
                        value: _agreeTerms,
                        onChanged: (v) => setState(() => _agreeTerms = v ?? false),
                        activeColor: AppColors.cyan,
                        side: const BorderSide(color: AppColors.textMuted, width: 1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: 'I agree to the ',
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                          children: [
                            TextSpan(text: 'Terms of Service', style: GoogleFonts.inter(
                              fontSize: 11, color: AppColors.cyan, fontWeight: FontWeight.w500,
                            )),
                            const TextSpan(text: ' and '),
                            TextSpan(text: 'Privacy Policy', style: GoogleFonts.inter(
                              fontSize: 11, color: AppColors.cyan, fontWeight: FontWeight.w500,
                            )),
                          ],
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Create Account ──
                  CyberButton(
                    label: 'Create Account',
                    isLoading: _loading,
                    onPressed: _register,
                    icon: Icons.arrow_forward_rounded,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Sign In Link ──
                  Center(
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: RichText(
                        text: TextSpan(
                          text: 'Already have an account? ',
                          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                          children: [
                            TextSpan(text: 'Sign In', style: GoogleFonts.inter(
                              fontSize: 13, color: AppColors.cyan, fontWeight: FontWeight.w700,
                            )),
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

  // ── Password strength chips ──
  Widget _buildPassStrengthRow() {
    final p = _passCtrl.text;
    final has6 = p.length >= 6;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(p);
    final hasNum = RegExp(r'[0-9]').hasMatch(p);
    final hasSpecial = RegExp(r'[!@#\$%\^\&\*\(\)\-\_=\+]').hasMatch(p);

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        _reqChip('6+ characters', has6),
        _reqChip('1 uppercase letter', hasUpper),
        _reqChip('1 number', hasNum),
        _reqChip('1 special character', hasSpecial),
      ],
    ).animate().fadeIn(duration: AppAnimations.fast);
  }

  Widget _reqChip(String label, bool met) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 12,
          color: met ? AppColors.success : AppColors.textMuted,
        ),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.inter(
          fontSize: 10,
          color: met ? AppColors.success : AppColors.textMuted,
          fontWeight: FontWeight.w500,
        )),
      ],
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
class _RegParticlePainter extends CustomPainter {
  final double progress;
  _RegParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(99);
    final paint = Paint();
    for (int i = 0; i < 25; i++) {
      final bx = rng.nextDouble() * size.width;
      final by = rng.nextDouble() * size.height;
      final speed = 0.15 + rng.nextDouble() * 0.5;
      final ps = 0.6 + rng.nextDouble() * 1.4;
      final y = (by - (progress * speed * size.height)) % size.height;
      final x = bx + sin((progress * 2 * pi) + i) * 10;
      final a = 0.08 + rng.nextDouble() * 0.15;
      paint.color = i % 3 == 0
          ? AppColors.purple.withValues(alpha: a)
          : AppColors.cyan.withValues(alpha: a);
      canvas.drawCircle(Offset(x, y), ps, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
