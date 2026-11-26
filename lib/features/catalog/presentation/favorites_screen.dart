import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/state_views.dart';
import '../application/catalog_providers.dart';
import '../domain/barber.dart';
import 'widgets/barber_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navFavorites),
        actions: const [AppBarLogo()],
      ),
      body: AsyncValueView<List<Barber>>(
        value: ref.watch(favoriteBarbersProvider),
        onRetry: () => ref.invalidate(barbersProvider),
        data: (barbers) => barbers.isEmpty
            ? EmptyView(
                icon: Icons.favorite_border_rounded,
                title: l10n.favoritesEmptyTitle,
                message: l10n.favoritesEmptyMessage,
              )
            : CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: AppSpacing.screen.copyWith(
                      top: AppSpacing.sm,
                      bottom: 120,
                    ),
                    sliver: BarberGrid(barbers: barbers),
                  ),
                ],
              ),
      ),
    );
  }
}
