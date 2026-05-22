/// CommerceOS — Home Screen
/// Premium hero section, categories, and trending products.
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
import '../../../shared/widgets/premium_card.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../domain/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, ref),
          SliverToBoxAdapter(child: _buildHeroSection(context)),
          SliverToBoxAdapter(child: _buildSectionHeader('Categories', onSeeAll: () {})),
          SliverToBoxAdapter(child: _buildCategories(context)),
          SliverToBoxAdapter(child: _buildSectionHeader('Trending', onSeeAll: () => context.push(AppRoutes.productList))),
          SliverToBoxAdapter(child: _buildTrendingProducts(context, ref)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, WidgetRef ref) {
    return SliverAppBar(
      floating: true, snap: true,
      backgroundColor: AppColors.background.withValues(alpha: 0.95),
      surfaceTintColor: Colors.transparent,
      title: Text('CommerceOS', style: GoogleFonts.orbitron(
        fontSize: 18, fontWeight: FontWeight.w700,
        color: AppColors.textPrimary, letterSpacing: 1.2,
      )),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
          onPressed: () {},
        ),
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.textSecondary),
              onPressed: () => context.push(AppRoutes.cart),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: AppColors.textMuted),
          onPressed: () async {
            final store = ref.read(secureStorageProvider);
            await store.clearAll();
            ref.read(authStatusProvider.notifier).state = AuthStatus.unauthenticated;
            if (context.mounted) context.go(AppRoutes.login);
          },
        ),
      ],
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: [BoxShadow(color: AppColors.cyan.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome Back', style: GoogleFonts.orbitron(
            fontSize: 20, fontWeight: FontWeight.w700,
            color: AppColors.background, letterSpacing: 1,
          )),
          const SizedBox(height: AppSpacing.sm),
          Text('Discover premium products curated for you.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.background.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: AppSpacing.md),
          GestureDetector(
            onTap: () => context.push(AppRoutes.productList),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.background, borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Text('Shop Now', style: AppTypography.labelMedium.copyWith(color: AppColors.cyan, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: AppAnimations.slow, curve: AppAnimations.entranceCurve)
        .slideY(begin: 0.08, end: 0);
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTypography.displaySmall),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Text('See All', style: AppTypography.labelSmall.copyWith(color: AppColors.cyan)),
            ),
        ],
      ),
    );
  }

  Widget _buildCategories(BuildContext context) {
    final cats = [
      {'icon': Icons.devices_rounded, 'name': 'Electronics'},
      {'icon': Icons.checkroom_rounded, 'name': 'Fashion'},
      {'icon': Icons.home_rounded, 'name': 'Home'},
      {'icon': Icons.sports_esports_rounded, 'name': 'Gaming'},
      {'icon': Icons.watch_rounded, 'name': 'Accessories'},
    ];
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) {
          final cat = cats[i];
          return GestureDetector(
            onTap: () => context.push(AppRoutes.productList),
            child: Column(
              children: [
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight, shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(cat['icon'] as IconData, color: AppColors.cyan, size: 26),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(cat['name'] as String, style: AppTypography.labelSmall),
              ],
            ),
          ).animate(delay: Duration(milliseconds: 100 * i)).fadeIn(duration: AppAnimations.normal).slideY(begin: 0.2, end: 0);
        },
      ),
    );
  }

  Widget _buildTrendingProducts(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(trendingProductsProvider);
    return productsAsync.when(
      loading: () => const HorizontalListSkeleton(itemWidth: 160, itemHeight: 200),
      error: (e, _) => Center(child: Text('Failed to load', style: AppTypography.bodyMedium)),
      data: (products) {
        if (products.isEmpty) {
          return Center(child: Text('No products yet.', style: AppTypography.bodyMedium));
        }
        return SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, i) {
              final p = products[i];
              return GestureDetector(
                onTap: () => context.push('/products/${p.id}'),
                child: PremiumCard(
                  padding: EdgeInsets.zero,
                  child: SizedBox(
                    width: 160,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 130, width: 160,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(AppSpacing.radiusMd),
                              topRight: Radius.circular(AppSpacing.radiusMd),
                            ),
                          ),
                          child: Center(child: Icon(Icons.image_rounded, color: AppColors.textMuted, size: 40)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name, style: AppTypography.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text('\$${p.price.toStringAsFixed(2)}', style: AppTypography.labelSmall.copyWith(color: AppColors.cyan)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate(delay: Duration(milliseconds: 80 * i)).fadeIn(duration: AppAnimations.normal).slideX(begin: 0.1, end: 0);
            },
          ),
        );
      },
    );
  }
}
