import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session.dart';
import '../../booking/presentation/widgets/cart_widgets.dart';
import '../application/catalog_providers.dart';
import '../domain/barber.dart';
import '../domain/service.dart';
import 'widgets/barber_strip.dart';
import 'widgets/catalog_widgets.dart';
import 'widgets/promo_banner_card.dart';
import 'widgets/service_widgets.dart';

/// Home: greeting, search, promo, our barbers (strip) and services (grid).
/// Booking starts from a service; barber profiles are for browsing.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final barbers = ref.watch(barbersProvider);
    final services = ref.watch(servicesProvider);
    final banner = ref.watch(shopSettingsProvider).value?.promoBanner;
    final servicesKey = GlobalKey();

    void scrollToServices() {
      final ctx = servicesKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: AppDurations.slow,
          curve: Curves.easeOutCubic,
        );
      }
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(barbersProvider);
          ref.invalidate(servicesProvider);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Hero(onSearch: () => context.push(Routes.search)),
            ),
            SliverPadding(
              padding: AppSpacing.screen,
              sliver: SliverList.list(
                children: [
                  if (banner != null && banner.active) ...[
                    AppSpacing.gapMd,
                    PromoBannerCard(banner: banner, onTap: scrollToServices),
                  ],
                  AppSpacing.gapLg,
                  SectionHeader(
                    title: l10n.ourBarbers,
                    action: l10n.seeAll,
                    onAction: () => context.push(Routes.search),
                  ),
                  AppSpacing.gapXs,
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: BarberStrip.height,
                child: AsyncValueView<List<Barber>>(
                  value: barbers,
                  onRetry: () => ref.invalidate(barbersProvider),
                  data: (list) => list.isEmpty
                      ? EmptyView(
                          icon: Icons.content_cut_rounded,
                          title: l10n.noBarbersTitle,
                        )
                      : BarberStrip(barbers: list),
                ),
              ),
            ),
            SliverPadding(
              padding: AppSpacing.screen.copyWith(top: AppSpacing.lg),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(key: servicesKey, title: l10n.ourServices),
              ),
            ),
            ..._serviceSlivers(context, ref, services),
            const SliverToBoxAdapter(child: SizedBox(height: 180)),
          ],
        ),
      ),
    );
  }

  List<Widget> _serviceSlivers(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Service>> services,
  ) {
    Widget boxed(Widget child) =>
        SliverToBoxAdapter(child: SizedBox(height: 260, child: child));
    return switch (services) {
      AsyncData(:final value) => [
        SliverPadding(
          padding: AppSpacing.screen.copyWith(top: AppSpacing.sm),
          sliver: ServiceGrid(services: value),
        ),
      ],
      AsyncError() => [
        boxed(ErrorView(onRetry: () => ref.invalidate(servicesProvider))),
      ],
      _ => [boxed(const LoadingView())],
    };
  }
}

/// Edge-to-edge shop photo with the logo, greeting, cart and search.
class _Hero extends ConsumerWidget {
  const _Hero({required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.palette;
    final top = MediaQuery.paddingOf(context).top;
    final name = ref.watch(currentUserProvider).value?.firstName ?? '';
    return SizedBox(
      height: top + 300,
      child: PhotoBackdrop(
        image: AppImages.bgShop,
        topShade: 0.45,
        midShade: 0.35,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            top + AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [ShopLogo(height: 40), Spacer(), CartButton()],
              ),
              const Spacer(),
              Text(
                name.isEmpty ? l10n.appName : l10n.helloName(name),
                style: context.text.headlineSmall?.copyWith(
                  shadows: const [Shadow(blurRadius: 12)],
                ),
              ),
              Text(
                l10n.homeSubtitle,
                style: context.text.bodyMedium?.copyWith(
                  color: p.textPrimary.withValues(alpha: 0.85),
                ),
              ),
              AppSpacing.gapMd,
              _SearchField(onTap: onSearch),
            ],
          ),
        ),
      ),
    );
  }
}

/// Looks like a text field; tapping opens the search page.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.surface.withValues(alpha: 0.88),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.field,
        side: BorderSide(color: p.border),
      ),
      child: InkWell(
        borderRadius: AppRadius.field,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: p.textMuted),
              AppSpacing.gapSm,
              Expanded(
                child: Text(
                  context.l10n.searchHint,
                  style: context.text.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
