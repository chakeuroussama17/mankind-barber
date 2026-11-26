import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../application/booking_providers.dart';

/// Gold bar shown above the bottom nav while the cart has items:
/// "2 items · RM85 — View cart".
class CartBar extends ConsumerWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l10n = context.l10n;
    final totals = ref.watch(cartTotalsProvider);

    return AnimatedSwitcher(
      duration: AppDurations.medium,
      transitionBuilder: (child, anim) => SizeTransition(
        sizeFactor: anim,
        alignment: Alignment.bottomCenter,
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: totals.count == 0
          ? const SizedBox(width: double.infinity)
          : Padding(
              key: const ValueKey('cart-bar'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Material(
                color: p.gold,
                borderRadius: AppRadius.card,
                child: InkWell(
                  borderRadius: AppRadius.card,
                  onTap: () => context.push(Routes.cart),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        CartIconBadge(count: totals.count, onGold: true),
                        AppSpacing.gapSm,
                        Expanded(
                          child: Text(
                            '${l10n.cartItemsCount(totals.count)} · '
                            '${context.money(totals.cents)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall?.copyWith(
                              color: p.onGold,
                            ),
                          ),
                        ),
                        Text(
                          l10n.viewCart,
                          style: context.text.labelLarge?.copyWith(
                            color: p.onGold,
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: p.onGold),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Bag icon with a count bubble.
class CartIconBadge extends StatelessWidget {
  const CartIconBadge({super.key, required this.count, this.onGold = false});

  final int count;
  final bool onGold;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Badge(
      isLabelVisible: count > 0,
      backgroundColor: onGold ? p.onGold : p.gold,
      textColor: onGold ? p.gold : p.onGold,
      label: Text('$count'),
      child: Icon(
        Icons.shopping_bag_outlined,
        color: onGold ? p.onGold : p.textPrimary,
      ),
    );
  }
}

/// Header icon button that opens the cart.
class CartButton extends ConsumerWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final count = ref.watch(cartTotalsProvider).count;
    return IconButton(
      tooltip: context.l10n.yourCart,
      style: IconButton.styleFrom(
        backgroundColor: p.surface,
        side: BorderSide(color: p.border),
      ),
      onPressed: () => context.push(Routes.cart),
      icon: CartIconBadge(count: count),
    );
  }
}
