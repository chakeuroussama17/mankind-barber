import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/state_views.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../staff/application/staff_providers.dart';

/// Bookings and revenue for the last 7 / 30 / 90 days.
class AdminStatsScreen extends ConsumerStatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  ConsumerState<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends ConsumerState<AdminStatsScreen> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final stats = ref.watch(statsProvider(_days));
    final services = ref.watch(servicesByIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminStats),
        actions: const [AppBarLogo()],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(statsProvider(_days)),
        child: ListView(
          padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xl),
          children: [
            SegmentedButton<int>(
              segments: [
                for (final d in [7, 30, 90])
                  ButtonSegment(value: d, label: Text(l10n.daysCount(d))),
              ],
              selected: {_days},
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: p.gold,
                selectedForegroundColor: p.onGold,
                side: BorderSide(color: p.border),
              ),
              onSelectionChanged: (s) => setState(() => _days = s.first),
            ),
            AppSpacing.gapSm,
            Text(l10n.statsRangeHint, style: context.text.bodySmall),
            AppSpacing.gapMd,
            AsyncValueView<ShopStats>(
              value: stats,
              onRetry: () => ref.invalidate(statsProvider(_days)),
              loading: const SizedBox(height: 240, child: LoadingView()),
              data: (s) {
                if (s.total == 0) {
                  return SizedBox(
                    height: 280,
                    child: EmptyView(
                      icon: Icons.insights_rounded,
                      title: l10n.noStatsYet,
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero number: revenue.
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.kpiRevenue,
                              style: context.text.bodyMedium,
                            ),
                            Text(
                              context.money(s.revenueCents),
                              style: context.text.headlineMedium?.copyWith(
                                color: p.gold,
                              ),
                            ),
                            Text(
                              l10n.revenueNote,
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    AppSpacing.gapSm,
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: AppSpacing.sm,
                      crossAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 2.1,
                      children: [
                        _Tile(label: l10n.kpiBookings, value: '${s.total}'),
                        _Tile(
                          label: l10n.kpiCompleted,
                          value: '${s.completed}',
                        ),
                        _Tile(
                          label: l10n.kpiBookedAhead,
                          value: context.money(s.expectedCents),
                          sub: '${s.upcoming}',
                        ),
                        _Tile(
                          label: l10n.kpiNoShowsCancelled,
                          value: '${s.noShow} · ${s.cancelled}',
                        ),
                      ],
                    ),
                    if (s.perBarber.isNotEmpty) ...[
                      AppSpacing.gapLg,
                      _BarList(
                        title: l10n.cutsByBarber,
                        rows: s.perBarber,
                        valueLabel: (v) => l10n.cutsCount(v),
                      ),
                    ],
                    if (s.perService.isNotEmpty) ...[
                      AppSpacing.gapLg,
                      _BarList(
                        title: l10n.bookingsByService,
                        rows: [
                          for (final (id, n) in s.perService)
                            (
                              services[id] == null
                                  ? id
                                  : context.tr(services[id]!.name),
                              n,
                            ),
                        ],
                        valueLabel: (v) => '$v',
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value, this.sub});

  final String label;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: context.text.titleLarge),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single-series horizontal bars: one gold hue, no legend (the title names
/// it), 4px rounded data end anchored at the baseline, values in text ink.
class _BarList extends StatelessWidget {
  const _BarList({
    required this.title,
    required this.rows,
    required this.valueLabel,
  });

  final String title;
  final List<(String, int)> rows;
  final String Function(int) valueLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final max = rows.fold<int>(1, (m, r) => r.$2 > m ? r.$2 : m);
    final shown = rows.take(8).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleSmall),
            AppSpacing.gapMd,
            for (final (label, value) in shown) ...[
              Semantics(
                label: '$label: ${valueLabel(value)}',
                child: Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall,
                      ),
                    ),
                    AppSpacing.gapSm,
                    Expanded(
                      child: LayoutBuilder(
                        builder: (_, c) => Align(
                          alignment: Alignment.centerLeft,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: value / max),
                            duration: AppDurations.slow,
                            curve: Curves.easeOutCubic,
                            builder: (_, f, _) => Container(
                              width: (c.maxWidth * f).clamp(4, c.maxWidth),
                              height: 10,
                              decoration: BoxDecoration(
                                color: p.gold,
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    AppSpacing.gapSm,
                    SizedBox(
                      width: 56,
                      child: Text(
                        valueLabel(value),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelMedium?.copyWith(
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapSm,
            ],
          ],
        ),
      ),
    );
  }
}
