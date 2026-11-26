import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/state_views.dart';
import '../application/catalog_providers.dart';
import '../domain/barber.dart';
import 'widgets/catalog_widgets.dart';
import 'widgets/service_widgets.dart';

/// Barber profile (browse only): photo, bio, services, weekly hours and
/// upcoming days off. Booking happens from a service page; tapping one of
/// this barber's services opens it with the barber pre-selected.
class BarberDetailsScreen extends ConsumerWidget {
  const BarberDetailsScreen({super.key, required this.barberId});

  final String barberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      body: AsyncValueView<Barber?>(
        value: ref.watch(barberProvider(barberId)),
        onRetry: () => ref.invalidate(barberProvider(barberId)),
        data: (b) => b == null
            ? SafeArea(
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: BackButton(),
                    ),
                    Expanded(
                      child: EmptyView(
                        icon: Icons.person_off_outlined,
                        title: l10n.barberNotFound,
                      ),
                    ),
                  ],
                ),
              )
            : _BarberProfile(barber: b),
      ),
    );
  }
}

class _BarberProfile extends ConsumerWidget {
  const _BarberProfile({required this.barber});

  final Barber barber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l10n = context.l10n;
    final b = barber;
    final servicesById = ref.watch(servicesByIdProvider);
    final services = [for (final id in b.serviceIds) ?servicesById[id]];
    final today = DateUtils.dateOnly(DateTime.now());
    final upcomingOff =
        (b.daysOff
                .map(DateTime.tryParse)
                .whereType<DateTime>()
                .where((d) => !d.isBefore(today))
                .toList()
              ..sort())
            .take(6)
            .toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 320,
          backgroundColor: p.background,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: FavoriteButton(barberId: b.id),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (b.photoUrl != null)
                  Hero(
                    tag: 'barber-${b.id}',
                    child: BarberAvatar(
                      barber: b,
                      borderRadius: BorderRadius.zero,
                      fontSize: 72,
                    ),
                  )
                else ...[
                  // No portrait yet: the shop's chair behind a gold monogram.
                  const PhotoBackdrop(
                    image: AppImages.bgChair,
                    topShade: 0.5,
                    midShade: 0.55,
                  ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [p.gold, p.goldDeep]),
                        boxShadow: const [
                          BoxShadow(color: Colors.black54, blurRadius: 24),
                        ],
                      ),
                      child: Hero(
                        tag: 'barber-${b.id}',
                        child: BarberAvatar(
                          barber: b,
                          size: 132,
                          borderRadius: BorderRadius.circular(66),
                          fontSize: 48,
                        ),
                      ),
                    ),
                  ),
                ],
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.55, 1],
                      colors: [p.background.withValues(alpha: 0), p.background],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xxl),
          sliver: SliverList.list(
            children: [
              Text(b.name, style: context.text.headlineSmall),
              AppSpacing.gapXs,
              Row(
                children: [
                  RatingPill(rating: b.rating, onDark: false),
                  AppSpacing.gapSm,
                  Flexible(
                    child: Text(
                      '${l10n.reviewsCount(b.ratingCount)} · '
                      '${l10n.servicesCount(services.length)}',
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
              if (context.tr(b.bio).isNotEmpty) ...[
                AppSpacing.gapLg,
                Text(l10n.aboutBarber, style: context.text.titleMedium),
                AppSpacing.gapXs,
                Text(context.tr(b.bio), style: context.text.bodyMedium),
              ],
              AppSpacing.gapLg,
              Text(l10n.ourServices, style: context.text.titleMedium),
              AppSpacing.gapSm,
              for (final s in services) ...[
                ServiceListTile(
                  service: s,
                  onTap: () =>
                      context.push(Routes.service(s.id, barberId: b.id)),
                ),
                AppSpacing.gapXs,
              ],
              AppSpacing.gapLg,
              Text(l10n.workingHours, style: context.text.titleMedium),
              AppSpacing.gapSm,
              _WeeklyHours(barber: b, today: today),
              if (upcomingOff.isNotEmpty) ...[
                AppSpacing.gapLg,
                Text(l10n.upcomingDaysOff, style: context.text.titleMedium),
                AppSpacing.gapSm,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final d in upcomingOff)
                      Chip(
                        avatar: Icon(
                          Icons.beach_access_outlined,
                          size: 16,
                          color: p.warning,
                        ),
                        label: Text(context.dayMonth(d)),
                        backgroundColor: p.surface,
                        side: BorderSide(color: p.border),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Monday-to-Sunday table; today's row is highlighted.
class _WeeklyHours extends StatelessWidget {
  const _WeeklyHours({required this.barber, required this.today});

  final Barber barber;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    // 2024-01-01 was a Monday.
    String dayName(int wd) =>
        DateFormat.EEEE(lang).format(DateTime(2024, 1, wd));

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          children: [
            for (var wd = 1; wd <= 7; wd++)
              Builder(
                builder: (context) {
                  final day = barber.workingHours.forWeekday(wd);
                  final isToday = today.weekday == wd;
                  final style = context.text.bodyMedium?.copyWith(
                    color: isToday ? p.gold : null,
                    fontWeight: isToday ? FontWeight.w600 : null,
                  );
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 110,
                          child: Text(dayName(wd), style: style),
                        ),
                        Expanded(
                          child: day.isOpen
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${Formatters.timeOfDay(day.hours!.start)} – '
                                      '${Formatters.timeOfDay(day.hours!.end)}',
                                      style: style,
                                    ),
                                    for (final br in day.breaks)
                                      Text(
                                        l10n.breakHours(
                                          Formatters.timeOfDay(br.start),
                                          Formatters.timeOfDay(br.end),
                                        ),
                                        style: context.text.bodySmall,
                                      ),
                                  ],
                                )
                              : Text(
                                  l10n.closedDay,
                                  textAlign: TextAlign.end,
                                  style: style?.copyWith(color: p.textMuted),
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
