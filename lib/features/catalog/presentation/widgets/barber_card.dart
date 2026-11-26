import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/barber.dart';
import 'catalog_widgets.dart';

/// Grid card: photo with rating and favourite overlays, name, starting price.
class BarberCard extends StatelessWidget {
  const BarberCard({super.key, required this.barber});

  final Barber barber;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final price = barber.startingPriceCents;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.barber(barber.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'barber-${barber.id}',
                      child: BarberAvatar(
                        barber: barber,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(AppRadius.sm),
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.xs,
                      bottom: AppSpacing.xs,
                      child: RatingPill(rating: barber.rating),
                    ),
                    Positioned(
                      right: AppSpacing.xxs,
                      top: AppSpacing.xxs,
                      child: FavoriteButton(barberId: barber.id),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxs,
                  AppSpacing.sm,
                  AppSpacing.xxs,
                  AppSpacing.xxs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      barber.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (price != null)
                      Text(
                        context.l10n.fromPrice(context.money(price)),
                        style: context.text.bodySmall?.copyWith(color: p.gold),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two-column barber grid as a sliver.
class BarberGrid extends StatelessWidget {
  const BarberGrid({super.key, required this.barbers});

  final List<Barber> barbers;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.74,
      ),
      itemCount: barbers.length,
      itemBuilder: (_, i) => BarberCard(barber: barbers[i]),
    );
  }
}

/// List row used on the Search tab.
class BarberListTile extends StatelessWidget {
  const BarberListTile({super.key, required this.barber});

  final Barber barber;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final price = barber.startingPriceCents;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.barber(barber.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              BarberAvatar(
                barber: barber,
                size: 64,
                fontSize: 20,
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.sm),
                ),
              ),
              AppSpacing.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(barber.name, style: context.text.titleSmall),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, size: 16, color: p.gold),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            '${barber.rating.toStringAsFixed(1)} · '
                            '${l10n.servicesCount(barber.serviceIds.length)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    if (price != null)
                      Text(
                        l10n.fromPrice(context.money(price)),
                        style: context.text.bodySmall?.copyWith(color: p.gold),
                      ),
                  ],
                ),
              ),
              FavoriteButton(barberId: barber.id, filled: false),
            ],
          ),
        ),
      ),
    );
  }
}
