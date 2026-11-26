import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/models/localized_text.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand.dart';
import '../../domain/shop_settings.dart';

/// Gold promo card on Home (e.g. "20% Off"). Content comes from
/// settings/app.promoBanner, editable by the admin.
class PromoBannerCard extends StatelessWidget {
  const PromoBannerCard({super.key, required this.banner, this.onTap});

  final PromoBanner banner;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: AppRadius.card,
      child: Material(
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.gold, p.goldDeep],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                if (banner.imageUrl case final url?)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: 0.55,
                        heightFactor: 1,
                        child: ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (r) => const LinearGradient(
                            colors: [Colors.transparent, Colors.black],
                            stops: [0, 0.6],
                          ).createShader(r),
                          child: AppImages.image(
                            url,
                            fallback: const SizedBox(),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Positioned(
                    right: -18,
                    bottom: -24,
                    child: Icon(
                      Icons.content_cut_rounded,
                      size: 150,
                      color: p.onGold.withValues(alpha: 0.10),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(banner.title),
                        style: context.text.headlineMedium?.copyWith(
                          color: p.onGold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppSpacing.gapXs,
                      FractionallySizedBox(
                        widthFactor: 0.7,
                        child: Text(
                          context.tr(banner.subtitle),
                          style: context.text.bodyMedium?.copyWith(
                            color: p.onGold.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      AppSpacing.gapMd,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: p.onGold,
                          borderRadius: AppRadius.pillAll,
                        ),
                        child: Text(
                          context.l10n.bookNow,
                          style: context.text.labelMedium?.copyWith(
                            color: p.gold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
