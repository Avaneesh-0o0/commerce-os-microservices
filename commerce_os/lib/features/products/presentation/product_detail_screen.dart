/// CommerceOS — Product Detail Screen
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_animations.dart';
import '../../../shared/widgets/cyber_button.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/widgets/state_widgets.dart';
import '../domain/product_providers.dart';
import '../../cart/domain/cart_providers.dart';

class ProductDetailScreen extends ConsumerWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailProvider(productId));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('Details', style: AppTypography.displaySmall),
      ),
      body: productAsync.when(
        loading: () => Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(children: [
            ShimmerBox(width: double.infinity, height: 280),
            const SizedBox(height: AppSpacing.md),
            ShimmerBox(width: double.infinity, height: 24),
            const SizedBox(height: AppSpacing.sm),
            ShimmerBox(width: 120, height: 18),
          ]),
        ),
        error: (e, _) => ErrorStateWidget(
          message: 'Failed to load product.',
          onRetry: () => ref.invalidate(productDetailProvider(productId)),
        ),
        data: (product) {
          if (product == null) {
            return const EmptyStateWidget(title: 'Product Not Found', icon: Icons.error_outline_rounded);
          }
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image placeholder
                Container(
                  width: double.infinity, height: 300,
                  color: AppColors.surfaceLight,
                  child: Center(child: Icon(Icons.image_rounded, color: AppColors.textMuted, size: 60)),
                ).animate().fadeIn(duration: AppAnimations.slow),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: AppTypography.displayMedium)
                          .animate().fadeIn(delay: 100.ms, duration: AppAnimations.normal),
                      const SizedBox(height: AppSpacing.sm),
                      Text('\$${product.price.toStringAsFixed(2)}',
                        style: AppTypography.displaySmall.copyWith(color: AppColors.cyan),
                      ).animate().fadeIn(delay: 200.ms, duration: AppAnimations.normal),
                      const SizedBox(height: AppSpacing.md),
                      if (product.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: AppColors.cyan.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Text(product.category!, style: AppTypography.labelSmall.copyWith(color: AppColors.cyan)),
                        ).animate().fadeIn(delay: 250.ms, duration: AppAnimations.normal),
                      const SizedBox(height: AppSpacing.lg),
                      Text('Description', style: AppTypography.labelLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Text(product.description.isNotEmpty ? product.description : 'No description available.',
                        style: AppTypography.bodyMedium,
                      ).animate().fadeIn(delay: 300.ms, duration: AppAnimations.normal),
                      const SizedBox(height: AppSpacing.md),
                      Row(children: [
                        Icon(Icons.inventory_2_outlined, color: AppColors.textMuted, size: 16),
                        const SizedBox(width: AppSpacing.xs),
                        Text('${product.stockQuantity} in stock',
                          style: AppTypography.bodySmall.copyWith(
                            color: product.stockQuantity > 0 ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ]),
                      const SizedBox(height: AppSpacing.xl),
                      CyberButton(
                        label: 'Add to Cart',
                        icon: Icons.add_shopping_cart_rounded,
                        width: double.infinity,
                        onPressed: product.stockQuantity > 0
                            ? () {
                                ref.read(cartProvider.notifier).addItem(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Added to cart', style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
                                    backgroundColor: AppColors.surfaceLight,
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              }
                            : null,
                      ).animate().fadeIn(delay: 400.ms, duration: AppAnimations.normal).slideY(begin: 0.1, end: 0),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
