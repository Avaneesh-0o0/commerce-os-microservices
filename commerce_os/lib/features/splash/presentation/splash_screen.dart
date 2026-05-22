// CommerceOS — Cinematic Splash Screen
// Uses actual logoec.png + background.png assets.
// 5-step boot sequence with glowing progress line.
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_animations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/providers/global_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  final List<String> _messages = [
    'Initializing CommerceOS...',
    'Connecting Services...',
    'Loading Session...',
    'System Ready.',
  ];
  int _msgIndex = 0;
  double _progress = 0.0;
  bool _showBg = false;
  bool _showLogo = false;
  bool _showText = false;
  bool _showProgress = false;

  late AnimationController _glowCtrl;
  late AnimationController _particleCtrl;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
    _runSequence();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSequence() async {
    // Step 1: Background fades in
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _showBg = true);

    // Step 2: Logo appears with glow
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _showLogo = true);

    // Step 3: Init text
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _showText = true);

    // Step 4: Progress through messages
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _showProgress = true);

    for (int i = 0; i < _messages.length; i++) {
      await Future.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;
      setState(() {
        _msgIndex = i;
        _progress = (i + 1) / _messages.length;
      });
    }

    // Step 5: Navigate
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final storage = ref.read(secureStorageProvider);
    final token = await storage.getAccessToken();
    if (token != null) {
      ref.read(authStatusProvider.notifier).state = AuthStatus.authenticated;
      if (mounted) context.go(AppRoutes.home);
    } else {
      ref.read(authStatusProvider.notifier).state = AuthStatus.unauthenticated;
      if (mounted) context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Background image ──
          if (_showBg)
            Positioned.fill(
              child: Image.asset(
                'assets/images/background.png',
                fit: BoxFit.cover,
                opacity: const AlwaysStoppedAnimation(0.4),
              ),
            ).animate().fadeIn(duration: 1500.ms, curve: Curves.easeOut),

          // ── Dark vignette overlay ──
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    AppColors.background.withValues(alpha: 0.3),
                    AppColors.background.withValues(alpha: 0.95),
                  ],
                ),
              ),
            ),
          ),

          // ── Subtle particles ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleCtrl,
              builder: (_, __) => CustomPaint(
                painter: _SplashParticlePainter(_particleCtrl.value),
              ),
            ),
          ),

          // ── Main Content ──
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Logo with glow ──
                if (_showLogo)
                  AnimatedBuilder(
                    animation: _glowCtrl,
                    builder: (_, __) {
                      final glow = 0.3 + _glowCtrl.value * 0.4;
                      return Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.cyan.withValues(alpha: glow * 0.3),
                              blurRadius: 50 + (_glowCtrl.value * 30),
                              spreadRadius: 5,
                            ),
                            BoxShadow(
                              color: AppColors.purple.withValues(alpha: glow * 0.2),
                              blurRadius: 60 + (_glowCtrl.value * 20),
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/logoec.png',
                          width: 100,
                          height: 100,
                        ),
                      );
                    },
                  ).animate()
                      .fadeIn(duration: AppAnimations.splash, curve: AppAnimations.entranceCurve)
                      .scale(begin: const Offset(0.6, 0.6), end: const Offset(1.0, 1.0),
                          duration: AppAnimations.splash, curve: AppAnimations.entranceCurve),

                const SizedBox(height: AppSpacing.lg),

                // ── Brand name ──
                if (_showLogo)
                  Text('CommerceOS', style: GoogleFonts.orbitron(
                    fontSize: 28, fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary, letterSpacing: 3,
                  )).animate()
                      .fadeIn(delay: 300.ms, duration: AppAnimations.slow),

                if (_showLogo)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('COMMERCE • INTELLIGENCE • FUTURE',
                      style: GoogleFonts.inter(
                        fontSize: 9, color: AppColors.textMuted,
                        letterSpacing: 3, fontWeight: FontWeight.w500,
                      ),
                    ),
                  ).animate().fadeIn(delay: 500.ms, duration: AppAnimations.slow),

                const SizedBox(height: AppSpacing.xxl),

                // ── System init text ──
                if (_showText)
                  AnimatedSwitcher(
                    duration: AppAnimations.normal,
                    switchInCurve: AppAnimations.entranceCurve,
                    child: Text(
                      _messages[_msgIndex],
                      key: ValueKey(_msgIndex),
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 12,
                        color: AppColors.cyan.withValues(alpha: 0.8),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ).animate().fadeIn(duration: AppAnimations.normal),

                const SizedBox(height: AppSpacing.lg),

                // ── Glowing progress line ──
                if (_showProgress)
                  SizedBox(
                    width: 220,
                    child: Stack(
                      children: [
                        // Background track
                        Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                        // Animated fill
                        AnimatedContainer(
                          duration: AppAnimations.slow,
                          curve: AppAnimations.defaultCurve,
                          width: 220 * _progress,
                          height: 2,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(1),
                            gradient: AppColors.primaryGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.cyan.withValues(alpha: 0.5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: AppAnimations.normal),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashParticlePainter extends CustomPainter {
  final double progress;
  _SplashParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(77);
    final paint = Paint();
    for (int i = 0; i < 25; i++) {
      final bx = rng.nextDouble() * size.width;
      final by = rng.nextDouble() * size.height;
      final speed = 0.15 + rng.nextDouble() * 0.5;
      final ps = 0.8 + rng.nextDouble() * 1.5;
      final y = (by - (progress * speed * size.height)) % size.height;
      final x = bx + sin((progress * 2 * pi) + i) * 10;
      final a = 0.08 + rng.nextDouble() * 0.15;
      paint.color = i % 2 == 0
          ? AppColors.cyan.withValues(alpha: a)
          : AppColors.purple.withValues(alpha: a);
      canvas.drawCircle(Offset(x, y), ps, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
