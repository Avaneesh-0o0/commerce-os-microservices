/// CommerceOS — PremiumCard
///
/// Reusable card with consistent border, shadow, and optional gradient.
/// Uses subtle tap elevation per Motion Design Rules.
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_animations.dart';

class PremiumCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final bool useGradient;
  final bool showBorder;

  const PremiumCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.useGradient = false,
    this.showBorder = true,
  });

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimations.fast,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: AppAnimations.cardTapScale,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppAnimations.defaultCurve,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: widget.onTap != null ? (_) => _controller.forward() : null,
        onTapUp: widget.onTap != null ? (_) => _controller.reverse() : null,
        onTapCancel: widget.onTap != null ? () => _controller.reverse() : null,
        onTap: widget.onTap,
        child: Container(
          padding: widget.padding ??
              const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            gradient: widget.useGradient ? AppColors.cardGradient : null,
            color: widget.useGradient ? null : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: widget.showBorder
                ? Border.all(color: AppColors.border, width: 1)
                : null,
            boxShadow: AppShadows.soft,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
