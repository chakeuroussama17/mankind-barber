import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/barber.dart';
import 'catalog_widgets.dart';

/// Horizontal row of barber photo cards (name + rating). Tapping opens the
/// barber's profile.
class BarberStrip extends StatelessWidget {
  const BarberStrip({super.key, required this.barbers});

  final List<Barber> barbers;

  static const double cardWidth = 124;
  static const double height = 196;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screen,
        itemCount: barbers.length,
        separatorBuilder: (_, _) => AppSpacing.gapSm,
        itemBuilder: (_, i) => _BarberStripCard(barber: barbers[i]),
      ),
    );
  }
}

class _BarberStripCard extends StatelessWidget {
  const _BarberStripCard({required this.barber});

  final Barber barber;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: BarberStrip.cardWidth,
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () => context.push(Routes.barber(barber.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'barber-${barber.id}',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.card,
                        border: Border.all(color: p.border),
                      ),
                      child: BarberAvatar(barber: barber, fontSize: 30),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.xs,
                    bottom: AppSpacing.xs,
                    child: RatingPill(rating: barber.rating),
                  ),
                ],
              ),
            ),
            AppSpacing.gapXs,
            Text(
              barber.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}
