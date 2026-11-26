import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import 'brand.dart';

/// The shop logo with a thin gold rule under it. [size] is roughly the
/// logo's height; [showName] adds the rule and tagline space.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72, this.showName = true});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShopLogo(height: size),
        if (showName) ...[
          AppSpacing.gapSm,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 1,
                color: p.gold.withValues(alpha: 0.6),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Icon(Icons.content_cut_rounded, size: 14, color: p.gold),
              ),
              Container(
                width: 28,
                height: 1,
                color: p.gold.withValues(alpha: 0.6),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
