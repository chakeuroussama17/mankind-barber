import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../../booking/domain/booking.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/shop_settings.dart';
import '../application/staff_providers.dart';
import '../data/staff_repository.dart';

/// Staff agenda: pick a day, see its bookings, settle them.
class AgendaScreen extends ConsumerStatefulWidget {
  const AgendaScreen({super.key});

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _day = _today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider).value;
    final isAdmin = user?.role == UserRole.admin;
    final barberFilter = ref.watch(agendaBarberProvider);

    if (!isAdmin && user?.barberId == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.navAgenda),
          actions: const [AppBarLogo()],
        ),
        body: EmptyView(
          icon: Icons.link_off_rounded,
          title: l10n.noBarberProfile,
        ),
      );
    }

    final week = ref.watch(agendaWeekProvider).value ?? const <Booking>[];
    final countByDay = <DateTime, int>{};
    for (final b in week.where((b) => b.status != BookingStatus.cancelled)) {
      final d = DateUtils.dateOnly(b.startAt);
      countByDay[d] = (countByDay[d] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navAgenda),
        actions: [
          if (isAdmin)
            _BarberFilter(selected: barberFilter)
          else
            const AppBarLogo(),
        ],
      ),
      body: Column(
        children: [
          _AgendaDateStrip(
            today: _today,
            selected: _day,
            counts: countByDay,
            onSelect: (d) => setState(() => _day = d),
          ),
          AppSpacing.gapSm,
          Expanded(
            child: AsyncValueView<List<Booking>>(
              value: ref.watch(agendaDayProvider(_day)),
              onRetry: () => ref.invalidate(agendaDayProvider(_day)),
              data: (bookings) => _DayList(
                bookings: bookings,
                showBarber: barberFilter == null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarberFilter extends ConsumerWidget {
  const _BarberFilter({required this.selected});

  final String? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final barbers = ref.watch(barbersProvider).value ?? const [];
    final name = selected == null
        ? l10n.agendaAllBarbers
        : barbers.where((b) => b.id == selected).firstOrNull?.name ?? '';
    return PopupMenuButton<String?>(
      tooltip: l10n.agendaAllBarbers,
      initialValue: selected,
      onSelected: ref.read(agendaBarberProvider.notifier).set,
      itemBuilder: (_) => [
        PopupMenuItem(value: null, child: Text(l10n.agendaAllBarbers)),
        for (final b in barbers)
          PopupMenuItem(value: b.id, child: Text(b.name)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelLarge,
              ),
            ),
            const Icon(Icons.arrow_drop_down_rounded),
          ],
        ),
      ),
    );
  }
}

class _AgendaDateStrip extends StatelessWidget {
  const _AgendaDateStrip({
    required this.today,
    required this.selected,
    required this.counts,
    required this.onSelect,
  });

  final DateTime today;
  final DateTime selected;
  final Map<DateTime, int> counts;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screen,
        itemCount: 14,
        separatorBuilder: (_, _) => AppSpacing.gapXs,
        itemBuilder: (_, i) {
          final d = today.add(Duration(days: i));
          final isSelected = DateUtils.isSameDay(d, selected);
          final count = counts[d] ?? 0;
          final fg = isSelected ? p.onGold : p.textPrimary;
          return GestureDetector(
            onTap: () => onSelect(d),
            child: AnimatedContainer(
              duration: AppDurations.medium,
              width: 60,
              decoration: BoxDecoration(
                color: isSelected ? p.gold : p.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: isSelected ? p.gold : p.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    i == 0 ? context.l10n.today : context.weekdayShort(d),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: context.text.labelSmall?.copyWith(color: fg),
                  ),
                  Text(
                    '${d.day}',
                    style: context.text.titleMedium?.copyWith(color: fg),
                  ),
                  // Dot per booking (max 4) so busy days stand out.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var k = 0; k < count.clamp(0, 4); k++)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? p.onGold : p.gold,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DayList extends StatelessWidget {
  const _DayList({required this.bookings, required this.showBarber});

  final List<Booking> bookings;
  final bool showBarber;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final active = bookings
        .where((b) => b.status != BookingStatus.cancelled)
        .toList();
    final expected = active
        .where((b) => b.status != BookingStatus.noShow)
        .fold<int>(0, (s, b) => s + b.priceCents);

    if (bookings.isEmpty) {
      return EmptyView(
        icon: Icons.event_available_outlined,
        title: l10n.agendaEmptyTitle,
        message: l10n.agendaEmptyMessage,
      );
    }

    return ListView(
      padding: AppSpacing.screen.copyWith(bottom: 140),
      children: [
        Row(
          children: [
            _Pill(
              icon: Icons.event_note_rounded,
              text: l10n.agendaBookingsCount(active.length),
            ),
            AppSpacing.gapXs,
            _Pill(
              icon: Icons.payments_outlined,
              text: l10n.agendaExpected(context.money(expected)),
            ),
          ],
        ),
        AppSpacing.gapMd,
        for (final b in bookings) ...[
          _AgendaCard(booking: b, showBarber: showBarber),
          AppSpacing.gapSm,
        ],
        if (bookings.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              l10n.agendaHint,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs + 2,
        ),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: p.gold),
            const SizedBox(width: AppSpacing.xxs),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgendaCard extends ConsumerStatefulWidget {
  const _AgendaCard({required this.booking, required this.showBarber});

  final Booking booking;
  final bool showBarber;

  @override
  ConsumerState<_AgendaCard> createState() => _AgendaCardState();
}

class _AgendaCardState extends ConsumerState<_AgendaCard> {
  bool _busy = false;

  Booking get b => widget.booking;

  Future<void> _complete() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final settings = ref.read(shopSettingsProvider).value;
    final uid = ref.read(currentUserProvider).value?.uid ?? '';
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(staffRepositoryProvider)
          .markCompleted(
            b,
            loyalty: settings?.loyalty ?? const LoyaltySettings(),
            staffUid: uid,
          );
      if (!mounted) return;
      if (result.rewardVoucherCode != null) {
        await showDialog<void>(
          context: context,
          builder: (d) => AlertDialog(
            icon: Icon(
              Icons.card_giftcard_rounded,
              color: context.palette.gold,
              size: 40,
            ),
            title: Text(l10n.rewardEarnedTitle),
            content: Text(
              l10n.rewardEarnedMessage(
                b.clientName,
                result.newCount,
                settings?.loyalty.rewardPercent ?? 20,
                result.rewardVoucherCode!,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d),
                child: Text(l10n.done),
              ),
            ],
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.markedCompleted(b.clientName, result.newCount)),
          ),
        );
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _notHappened(BookingStatus status) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(
          status == BookingStatus.noShow ? l10n.markNoShow : l10n.cancelBooking,
        ),
        content: Text(
          status == BookingStatus.noShow
              ? l10n.confirmNoShow(b.clientName)
              : l10n.confirmShopCancel(b.clientName),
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
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(staffRepositoryProvider)
          .markNotHappened(
            b,
            status,
            staffUid: ref.read(currentUserProvider).value?.uid ?? '',
          );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final (statusLabel, statusColor) = switch (b.status) {
      BookingStatus.confirmed => (l10n.statusConfirmed, p.success),
      BookingStatus.completed => (l10n.statusCompleted, p.gold),
      BookingStatus.cancelled => (l10n.statusCancelled, p.textMuted),
      BookingStatus.noShow => (l10n.statusNoShow, p.danger),
    };
    final faded = b.status == BookingStatus.cancelled;

    return Opacity(
      opacity: faded ? 0.55 : 1,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time block
                  Container(
                    width: 64,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: p.surfaceHigh,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(AppRadius.sm),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          Formatters.clock(b.startAt),
                          style: context.text.titleSmall?.copyWith(
                            color: p.gold,
                          ),
                        ),
                        Text(
                          Formatters.clock(b.endAt),
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.clientName.isEmpty ? '—' : b.clientName,
                          style: context.text.titleSmall,
                        ),
                        Text(
                          '${context.tr(b.serviceName)} · ${context.money(b.priceCents)}',
                          style: context.text.bodyMedium,
                        ),
                        if (widget.showBarber)
                          Text(
                            l10n.withBarber(b.barberName),
                            style: context.text.bodySmall,
                          ),
                        if (b.clientPhone != null)
                          Row(
                            children: [
                              Icon(
                                Icons.phone_rounded,
                                size: 14,
                                color: p.textMuted,
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              Flexible(
                                child: Text(
                                  b.clientPhone!,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        if (b.voucherId != null)
                          Row(
                            children: [
                              Icon(
                                Icons.local_offer_rounded,
                                size: 14,
                                color: p.gold,
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              Flexible(
                                child: Text(
                                  l10n.voucherApplied,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodySmall,
                                ),
                              ),
                            ],
                          ),
                      ],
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
              if (b.status == BookingStatus.confirmed) ...[
                AppSpacing.gapSm,
                if (_busy)
                  const LinearProgressIndicator(minHeight: 2)
                else
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(40),
                          ),
                          onPressed: _complete,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: Text(l10n.markCompleted),
                        ),
                      ),
                      AppSpacing.gapXs,
                      IconButton(
                        tooltip: l10n.markNoShow,
                        onPressed: () => _notHappened(BookingStatus.noShow),
                        icon: Icon(Icons.person_off_outlined, color: p.warning),
                      ),
                      IconButton(
                        tooltip: l10n.cancelBooking,
                        onPressed: () => _notHappened(BookingStatus.cancelled),
                        icon: Icon(Icons.event_busy_outlined, color: p.danger),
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
