import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/state_views.dart';
import '../../catalog/application/catalog_providers.dart';
import '../application/booking_providers.dart';
import '../data/booking_repository.dart';
import '../domain/booking.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.palette;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.myBookings),
          actions: const [AppBarLogo()],
          bottom: TabBar(
            indicatorColor: p.gold,
            labelColor: p.gold,
            unselectedLabelColor: p.textSecondary,
            dividerColor: p.border,
            tabs: [
              Tab(text: l10n.upcoming),
              Tab(text: l10n.past),
            ],
          ),
        ),
        body: AsyncValueView<List<Booking>>(
          value: ref.watch(myBookingsProvider),
          onRetry: () => ref.invalidate(myBookingsProvider),
          data: (all) {
            final upcoming = all.where((b) => b.isUpcoming).toList()
              ..sort((a, b) => a.startAt.compareTo(b.startAt));
            final past = all.where((b) => !b.isUpcoming).toList();
            return TabBarView(
              children: [
                _BookingList(
                  bookings: upcoming,
                  emptyTitle: l10n.noUpcomingTitle,
                  emptyMessage: l10n.noUpcomingMessage,
                  showBrowse: true,
                ),
                _BookingList(bookings: past, emptyTitle: l10n.noPastTitle),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.bookings,
    required this.emptyTitle,
    this.emptyMessage,
    this.showBrowse = false,
  });

  final List<Booking> bookings;
  final String emptyTitle;
  final String? emptyMessage;
  final bool showBrowse;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyView(
        icon: Icons.event_available_outlined,
        title: emptyTitle,
        message: emptyMessage,
        action: showBrowse
            ? TextButton.icon(
                onPressed: () => context.go(Routes.home),
                icon: const Icon(Icons.content_cut_rounded),
                label: Text(context.l10n.browseServices),
              )
            : null,
      );
    }
    return ListView.separated(
      padding: AppSpacing.screen.copyWith(top: AppSpacing.md, bottom: 140),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => AppSpacing.gapSm,
      itemBuilder: (_, i) => _BookingCard(booking: bookings[i]),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  Future<void> _confirmCancel(
    BuildContext context,
    WidgetRef ref,
    int notice,
  ) async {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final messenger = ScaffoldMessenger.of(context);
    final when =
        '${Formatters.longDate(booking.startAt, lang)}, ${Formatters.clock(booking.startAt)}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.cancelBooking),
        content: Text(
          l10n.cancelBookingConfirm(context.tr(booking.serviceName), when),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l10n.keepBooking),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            style: TextButton.styleFrom(
              foregroundColor: context.palette.danger,
            ),
            child: Text(l10n.cancelBooking),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref
          .read(bookingRepositoryProvider)
          .cancel(booking, noticeHours: notice);
      messenger.showSnackBar(SnackBar(content: Text(l10n.bookingCancelled)));
    } on CancelTooLateException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.cancelTooLate(notice))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final notice =
        ref.watch(shopSettingsProvider).value?.minCancelNoticeHours ?? 2;
    final canCancel = booking.canCancel(DateTime.now(), notice);

    final (statusLabel, statusColor) = switch (booking.status) {
      BookingStatus.confirmed => (l10n.statusConfirmed, p.success),
      BookingStatus.completed => (l10n.statusCompleted, p.gold),
      BookingStatus.cancelled => (l10n.statusCancelled, p.textMuted),
      BookingStatus.noShow => (l10n.statusNoShow, p.danger),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: booking.orderId == null
            ? null
            : () => context.push(Routes.receipt(booking.orderId!)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr(booking.serviceName),
                      style: context.text.titleSmall,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      statusLabel,
                      style: context.text.labelSmall?.copyWith(
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                l10n.withBarber(booking.barberName),
                style: context.text.bodySmall,
              ),
              AppSpacing.gapSm,
              Row(
                children: [
                  Icon(Icons.event_rounded, size: 16, color: p.gold),
                  const SizedBox(width: AppSpacing.xxs),
                  Expanded(
                    child: Text(
                      '${Formatters.longDate(booking.startAt, lang)} · '
                      '${Formatters.clock(booking.startAt)}–${Formatters.clock(booking.endAt)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    context.money(booking.priceCents),
                    style: context.text.titleSmall?.copyWith(color: p.gold),
                  ),
                ],
              ),
              if (booking.code != null ||
                  booking.status == BookingStatus.confirmed) ...[
                AppSpacing.gapSm,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        booking.code ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelMedium,
                      ),
                    ),
                    if (booking.status == BookingStatus.confirmed)
                      canCancel
                          ? TextButton(
                              onPressed: () =>
                                  _confirmCancel(context, ref, notice),
                              style: TextButton.styleFrom(
                                foregroundColor: p.danger,
                              ),
                              child: Text(l10n.cancelBooking),
                            )
                          : Flexible(
                              child: Text(
                                l10n.cancelTooLate(notice),
                                textAlign: TextAlign.end,
                                style: context.text.bodySmall,
                              ),
                            ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
