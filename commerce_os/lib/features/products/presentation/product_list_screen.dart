/// CommerceOS — Product List Screen
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_animations.dart';
import '../../../shared/widgets/premium_card.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/widgets/state_widgets.dart';
import '../domain/product_providers.dart';

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productListProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text('Products', style: AppTypography.displaySmall),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: productsAsync.when(
        loading: () => const ProductGridSkeleton(count: 6),
        error: (e, _) => ErrorStateWidget(
          message: 'Failed to load products.',
          onRetry: () => ref.invalidate(productListProvider),
        ),
        data: (products) {
          if (products.isEmpty) {
            return const EmptyStateWidget(
              title: 'No Products Found',
              subtitle: 'Check back later for new arrivals.',
              icon: Icons.storefront_rounded,
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.68,
              crossAxisSpacing: AppSpacing.md, mainAxisSpacing: AppSpacing.md,
            ),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              return GestureDetector(
                onTap: () => context.push('/products/${p.id}'),
                child: PremiumCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(AppSpacing.radiusMd),
                              topRight: Radius.circular(AppSpacing.radiusMd),
                            ),
                          ),
                          child: Center(child: Icon(Icons.image_rounded, color: AppColors.textMuted, size: 40)),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(p.name, style: AppTypography.labelMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text('\$${p.price.toStringAsFixed(2)}', style: AppTypography.labelLarge.copyWith(color: AppColors.cyan)),
                              if (p.category != null) ...[
                                const SizedBox(height: 2),
                                Text(p.category!, style: AppTypography.bodySmall.copyWith(fontSize: 10)),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: Duration(milliseconds: 60 * i)).fadeIn(duration: AppAnimations.normal).slideY(begin: 0.1, end: 0);
            },
          );
        },
      ),
    );
  }
}
