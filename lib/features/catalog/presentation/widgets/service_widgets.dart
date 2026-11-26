import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/models/localized_text.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand.dart';
import '../../domain/service.dart';

/// Service picture, or a gold illustration icon on a dark gradient when the
/// service has no photo yet (photos are uploaded by the admin in phase 4).
class ServiceArt extends StatelessWidget {
  const ServiceArt({
    super.key,
    required this.service,
    this.iconSize = 44,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.sm)),
  });

  final Service service;
  final double iconSize;
  final BorderRadius borderRadius;

  static IconData iconFor(String? key) => switch (key) {
    'content_cut' => Icons.content_cut_rounded,
    'gradient' => Icons.gradient_rounded,
    'face' => Icons.face_rounded,
    'auto_awesome' => Icons.auto_awesome_rounded,
    'spa' => Icons.spa_rounded,
    'child_care' => Icons.child_care_rounded,
    'water_drop' => Icons.water_drop_rounded,
    'visibility' => Icons.visibility_rounded,
    'palette' => Icons.palette_rounded,
    'waves' => Icons.waves_rounded,
    _ => Icons.content_cut_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final art = DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.5),
          radius: 1.2,
          colors: [p.surfaceHighest, p.surfaceHigh, p.background],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Large faint echo of the icon for depth.
          Positioned(
            right: -iconSize * 0.35,
            bottom: -iconSize * 0.35,
            child: Icon(
              iconFor(service.iconKey),
              size: iconSize * 2.2,
              color: p.gold.withValues(alpha: 0.07),
            ),
          ),
          Center(
            child: Icon(
              iconFor(service.iconKey),
              size: iconSize,
              color: p.gold,
            ),
          ),
        ],
      ),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: service.imageUrl == null
          ? art
          : AppImages.image(service.imageUrl!, fallback: art),
    );
  }
}

/// Grid card: picture, name, duration and price.
class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.service(service.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Hero(
                  tag: 'service-${service.id}',
                  child: ServiceArt(service: service),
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
                      context.tr(service.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: p.textMuted,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: Text(
                            context.duration(service.durationMinutes),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapXs,
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.money(service.priceCents),
                            maxLines: 1,
                            style: context.text.titleSmall?.copyWith(
                              color: p.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: p.gold,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: p.onGold,
                          ),
                        ),
                      ],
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

/// Two-column service grid as a sliver.
class ServiceGrid extends StatelessWidget {
  const ServiceGrid({super.key, required this.services});

  final List<Service> services;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.72,
      ),
      itemCount: services.length,
      itemBuilder: (_, i) => ServiceCard(service: services[i]),
    );
  }
}

/// Compact row: art, name, duration, price, chevron.
class ServiceListTile extends StatelessWidget {
  const ServiceListTile({super.key, required this.service, this.onTap});

  final Service service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ?? () => context.push(Routes.service(service.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 52,
                child: ServiceArt(service: service, iconSize: 24),
              ),
              AppSpacing.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(service.name),
                      style: context.text.titleSmall,
                    ),
                    Text(
                      context.duration(service.durationMinutes),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                context.money(service.priceCents),
                style: context.text.titleSmall?.copyWith(color: p.gold),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
