/// CommerceOS — Cart Screen
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_animations.dart';
import '../../../shared/widgets/cyber_button.dart';
import '../../../shared/widgets/premium_card.dart';
import '../../../shared/widgets/state_widgets.dart';
import '../domain/cart_providers.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('Cart', style: AppTypography.displaySmall),
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 22),
              onPressed: () => cartNotifier.clear(),
            ),
        ],
      ),
      body: cartItems.isEmpty
          ? const EmptyStateWidget(
              title: 'Your Cart is Empty',
              subtitle: 'Browse products and add items to get started.',
              icon: Icons.shopping_cart_outlined,
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: cartItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final item = cartItems[i];
                      return Dismissible(
                        key: ValueKey(item.product.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => cartNotifier.removeItem(item.product.id),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: const Icon(Icons.delete_rounded, color: AppColors.error),
                        ),
                        child: PremiumCard(
                          child: Row(
                            children: [
                              // Product image placeholder
                              Container(
                                width: 60, height: 60,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                ),
                                child: const Center(child: Icon(Icons.image_rounded, color: AppColors.textMuted, size: 24)),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              // Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product.name, style: AppTypography.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 2),
                                    Text('\$${item.subtotal.toStringAsFixed(2)}', style: AppTypography.labelSmall.copyWith(color: AppColors.cyan)),
                                  ],
                                ),
                              ),
                              // Quantity controls
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _QtyButton(icon: Icons.remove, onTap: () => cartNotifier.updateQuantity(item.product.id, item.quantity - 1)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                                    child: Text('${item.quantity}', style: AppTypography.labelMedium),
                                  ),
                                  _QtyButton(icon: Icons.add, onTap: () => cartNotifier.updateQuantity(item.product.id, item.quantity + 1)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ).animate(delay: Duration(milliseconds: 60 * i))
                          .fadeIn(duration: AppAnimations.normal)
                          .slideX(begin: 0.05, end: 0);
                    },
                  ),
                ),
                // Bottom checkout bar
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border, width: 1)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Total', style: AppTypography.bodySmall),
                              Text('\$${cartNotifier.total.toStringAsFixed(2)}',
                                style: AppTypography.displaySmall.copyWith(color: AppColors.cyan),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: CyberButton(
                            label: 'Checkout',
                            icon: Icons.payment_rounded,
                            onPressed: () {
                              // TODO: Navigate to checkout
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Checkout coming soon!', style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
                                  backgroundColor: AppColors.surfaceLight,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(child: Icon(icon, size: 14, color: AppColors.textPrimary)),
      ),
    );
  }
}
