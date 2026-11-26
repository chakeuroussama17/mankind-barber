import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../booking/domain/booking.dart';
import '../../staff/application/staff_providers.dart';

/// Admin dashboard: today at a glance + entry points to each admin area.
class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = DateUtils.dateOnly(DateTime.now());
    final week = ref.watch(agendaWeekProvider).value ?? const <Booking>[];
    final todays = week.where(
      (b) =>
          DateUtils.isSameDay(b.startAt, today) &&
          b.status != BookingStatus.cancelled,
    );
    final clients = ref.watch(clientsProvider).value?.length;

    final tiles = [
      (
        Icons.content_cut_rounded,
        l10n.adminBarbers,
        l10n.adminBarbersSub,
        Routes.adminBarbers,
      ),
      (
        Icons.design_services_outlined,
        l10n.adminServices,
        l10n.adminServicesSub,
        Routes.adminServices,
      ),
      (
        Icons.people_alt_outlined,
        l10n.adminClients,
        l10n.adminClientsSub,
        Routes.adminClients,
      ),
      (
        Icons.insights_rounded,
        l10n.adminStats,
        l10n.adminStatsSub,
        Routes.adminStats,
      ),
      (
        Icons.tune_rounded,
        l10n.adminSettings,
        l10n.adminSettingsSub,
        Routes.adminSettings,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navAdmin), actions: const [AppBarLogo()]),
      body: ListView(
        padding: AppSpacing.screen.copyWith(bottom: 140),
        children: [
          ClipRRect(
            borderRadius: AppRadius.card,
            child: SizedBox(
              height: 150,
              child: PhotoBackdrop(
                image: AppImages.bgVintage,
                topShade: 0.35,
                midShade: 0.5,
                fadeToBackground: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ShopLogo(height: 36),
                      const Spacer(),
                      Text(
                        Formatters.longDate(
                          today,
                          Localizations.localeOf(context).languageCode,
                        ),
                        style: context.text.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.gapMd,
          Row(
            children: [
              Expanded(
                child: _Kpi(
                  icon: Icons.event_note_rounded,
                  value: '${todays.length}',
                  label: l10n.kpiBookingsToday,
                ),
              ),
              AppSpacing.gapSm,
              Expanded(
                child: _Kpi(
                  icon: Icons.payments_outlined,
                  value: context.money(
                    todays.fold(0, (s, b) => s + b.priceCents),
                  ),
                  label: l10n.kpiExpectedToday,
                ),
              ),
              AppSpacing.gapSm,
              Expanded(
                child: _Kpi(
                  icon: Icons.people_alt_outlined,
                  value: clients == null ? '–' : '$clients',
                  label: l10n.adminClients,
                ),
              ),
            ],
          ),
          AppSpacing.gapLg,
          for (final (icon, title, sub, route) in tiles) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xxs,
                ),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.palette.goldSoft,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppRadius.sm),
                    ),
                  ),
                  child: Icon(icon, color: context.palette.gold),
                ),
                title: Text(title, style: context.text.titleSmall),
                subtitle: Text(sub, style: context.text.bodySmall),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(route),
              ),
            ),
            AppSpacing.gapXs,
          ],
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: p.gold),
            AppSpacing.gapXs,
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: context.text.titleLarge),
            ),
            Text(label, maxLines: 2, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}
