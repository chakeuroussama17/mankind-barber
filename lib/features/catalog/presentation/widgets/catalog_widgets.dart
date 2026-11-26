import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand.dart';
import '../../application/catalog_providers.dart';
import '../../domain/barber.dart';

/// Barber photo, or a monogram on a dark gradient when there's no photo.
class BarberAvatar extends StatelessWidget {
  const BarberAvatar({
    super.key,
    required this.barber,
    this.size,
    this.borderRadius = AppRadius.card,
    this.fontSize = 32,
  });

  final Barber barber;

  /// Square size; null fills the parent.
  final double? size;
  final BorderRadius borderRadius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final monogram = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.surfaceHighest, p.surfaceHigh, p.surface],
        ),
      ),
      child: Center(
        child: Text(
          barber.initials,
          style: context.text.headlineMedium?.copyWith(
            color: p.gold,
            fontSize: fontSize,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );

    final child = barber.photoUrl == null
        ? monogram
        : AppImages.image(barber.photoUrl!, fallback: monogram);

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(width: size, height: size, child: child),
    );
  }
}

/// Gold star + rating, e.g. "★ 4.9".
class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.rating, this.onDark = true});

  final double rating;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: onDark ? p.background.withValues(alpha: 0.75) : p.goldSoft,
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 16, color: p.gold),
          const SizedBox(width: 2),
          Text(
            rating.toStringAsFixed(1),
            style: context.text.labelMedium?.copyWith(
              color: p.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Heart toggle wired to the signed-in user's favourites.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.barberId, this.filled = true});

  final String barberId;

  /// Draw a dark circular backdrop (for use on top of images).
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l10n = context.l10n;
    final isFav = ref.watch(favoriteIdsProvider).contains(barberId);
    return IconButton(
      tooltip: isFav ? l10n.removeFavorite : l10n.addFavorite,
      style: filled
          ? IconButton.styleFrom(
              backgroundColor: p.background.withValues(alpha: 0.7),
              minimumSize: const Size.square(36),
              padding: EdgeInsets.zero,
            )
          : null,
      onPressed: () => ref.read(favoritesControllerProvider).toggle(barberId),
      icon: AnimatedSwitcher(
        duration: AppDurations.medium,
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(isFav),
          size: 20,
          color: isFav ? p.gold : p.textPrimary,
        ),
      ),
    );
  }
}

/// Section title with an optional trailing action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: context.text.titleMedium)),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    );
  }
}
