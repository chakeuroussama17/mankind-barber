import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/barber.dart';
import '../../catalog/domain/service.dart';
import '../../catalog/domain/working_hours.dart';
import '../../catalog/presentation/widgets/catalog_widgets.dart';
import '../../catalog/presentation/widgets/service_widgets.dart';
import '../application/booking_providers.dart';
import '../domain/booking.dart';
import '../domain/cart_item.dart';
import '../domain/slot_engine.dart';
import 'widgets/cart_widgets.dart';
import 'widgets/slot_picker.dart';

/// Service page: details, then barber -> day -> time -> add to cart.
class ServiceDetailsScreen extends ConsumerWidget {
  const ServiceDetailsScreen({
    super.key,
    required this.serviceId,
    this.initialBarberId,
  });

  final String serviceId;
  final String? initialBarberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider);
    return Scaffold(
      body: AsyncValueView(
        value: services,
        onRetry: () => ref.invalidate(servicesProvider),
        data: (list) {
          final service = list.where((s) => s.id == serviceId).firstOrNull;
          if (service == null) {
            return SafeArea(
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: BackButton(),
                  ),
                  Expanded(
                    child: EmptyView(
                      icon: Icons.search_off_rounded,
                      title: context.l10n.searchEmptyTitle,
                    ),
                  ),
                ],
              ),
            );
          }
          return _ServiceBooking(
            service: service,
            initialBarberId: initialBarberId,
          );
        },
      ),
    );
  }
}

class _ServiceBooking extends ConsumerStatefulWidget {
  const _ServiceBooking({required this.service, this.initialBarberId});

  final Service service;
  final String? initialBarberId;

  @override
  ConsumerState<_ServiceBooking> createState() => _ServiceBookingState();
}

class _ServiceBookingState extends ConsumerState<_ServiceBooking> {
  final _today = DateUtils.dateOnly(DateTime.now());
  String? _barberId;
  DateTime? _day;
  int? _minute;
  bool _initialised = false;

  Service get service => widget.service;

  List<DateTime> get _days {
    final window =
        ref.read(shopSettingsProvider).value?.bookingWindowDays ?? 30;
    return [
      for (var i = 0; i < window.clamp(1, 30); i++)
        _today.add(Duration(days: i)),
    ];
  }

  /// Prefer: the barber passed in, else one already in the cart who offers
  /// this service (so services can be back-to-back with the same person).
  void _initBarber(List<Barber> eligible) {
    if (_initialised || eligible.isEmpty) return;
    _initialised = true;
    final ids = eligible.map((b) => b.id).toSet();
    final fromCart = ref
        .read(cartProvider)
        .reversed
        .where((i) => ids.contains(i.barber.id))
        .firstOrNull;
    if (ids.contains(widget.initialBarberId)) {
      _barberId = widget.initialBarberId;
      _day = _firstOpenDay(eligible.firstWhere((b) => b.id == _barberId));
    } else if (fromCart != null) {
      // Same barber and same day as the other service, so the back-to-back
      // time is right there.
      _barberId = fromCart.barber.id;
      _day = fromCart.date;
    }
  }

  DateTime? _firstOpenDay(Barber b) =>
      _days.where((d) => b.statusOn(d) == DayStatus.open).firstOrNull;

  void _selectBarber(Barber b) => setState(() {
    _barberId = b.id;
    if (_day == null || b.statusOn(_day!) != DayStatus.open) {
      _day = _firstOpenDay(b);
    }
    _minute = null;
  });

  Future<void> _addToCart(Barber barber) async {
    final l10n = context.l10n;
    final item = CartItem(
      id: '${service.id}-${DateTime.now().microsecondsSinceEpoch}',
      service: service,
      barber: barber,
      date: _day!,
      startMinute: _minute!,
    );
    ref.read(cartProvider.notifier).add(item);
    setState(() => _minute = null);

    final when =
        '${context.dayMonth(item.date)}, '
        '${Formatters.timeOfDay(item.startMinute)}';
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: AppSpacing.screen.copyWith(bottom: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 48,
                color: context.palette.success,
              ),
              AppSpacing.gapSm,
              Text(l10n.addedToCartTitle, style: context.text.titleLarge),
              AppSpacing.gapXs,
              Text(
                l10n.addedToCartMessage(
                  context.tr(service.name),
                  barber.name,
                  when,
                ),
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
              AppSpacing.gapLg,
              PrimaryButton(
                label: l10n.continueToCart,
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.pushReplacement(Routes.cart);
                },
              ),
              AppSpacing.gapSm,
              SecondaryButton(
                label: l10n.addAnotherService,
                icon: const Icon(Icons.add_rounded, size: 20),
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.go(Routes.home);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final allBarbers = ref.watch(barbersProvider).value ?? const <Barber>[];
    final eligible = allBarbers
        .where((b) => b.serviceIds.contains(service.id))
        .toList();
    _initBarber(eligible);
    final barber = eligible.where((b) => b.id == _barberId).firstOrNull;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 240,
            backgroundColor: p.background,
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: AppSpacing.sm),
                child: CartButton(),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'service-${service.id}',
                child: ServiceArt(
                  service: service,
                  iconSize: 88,
                  borderRadius: BorderRadius.zero,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: AppSpacing.screen.copyWith(top: AppSpacing.md),
            sliver: SliverList.list(
              children: [
                Text(
                  context.tr(service.name),
                  style: context.text.headlineSmall,
                ),
                AppSpacing.gapXs,
                Row(
                  children: [
                    Text(
                      context.money(service.priceCents),
                      style: context.text.titleLarge?.copyWith(color: p.gold),
                    ),
                    AppSpacing.gapMd,
                    Icon(Icons.schedule_rounded, size: 18, color: p.textMuted),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      context.duration(service.durationMinutes),
                      style: context.text.bodyMedium,
                    ),
                  ],
                ),
                if (context.tr(service.description).isNotEmpty) ...[
                  AppSpacing.gapMd,
                  Text(
                    context.tr(service.description),
                    style: context.text.bodyMedium,
                  ),
                ],
                AppSpacing.gapLg,
                _StepTitle(number: 1, title: l10n.chooseBarber),
                AppSpacing.gapSm,
                if (eligible.isEmpty)
                  Text(l10n.noBarbersForService, style: context.text.bodyMedium)
                else
                  _BarberField(
                    barbers: eligible,
                    selected: barber,
                    onSelect: _selectBarber,
                  ),
                AppSpacing.gapLg,
                _StepTitle(number: 2, title: l10n.chooseDate),
                AppSpacing.gapSm,
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: _DateStrip(
              days: _days,
              today: _today,
              selected: _day,
              barber: barber,
              onSelect: (d) => setState(() {
                _day = d;
                _minute = null;
              }),
            ),
          ),
          SliverPadding(
            padding: AppSpacing.screen.copyWith(
              top: AppSpacing.lg,
              bottom: 140,
            ),
            sliver: SliverList.list(
              children: [
                _StepTitle(number: 3, title: l10n.chooseTime),
                AppSpacing.gapSm,
                if (barber == null || _day == null)
                  Text(l10n.pickBarberFirst, style: context.text.bodyMedium)
                else
                  _Slots(
                    service: service,
                    barber: barber,
                    day: _day!,
                    selected: _minute,
                    onSelect: (m) => setState(() => _minute = m),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(AppSpacing.md),
        child: PrimaryButton(
          label: l10n.addToCart(context.money(service.priceCents)),
          icon: const Icon(Icons.shopping_bag_outlined, size: 20),
          onPressed: barber != null && _day != null && _minute != null
              ? () => _addToCart(barber)
              : null,
        ),
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.number, required this.title});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: p.goldSoft, shape: BoxShape.circle),
          child: Text(
            '$number',
            style: context.text.labelMedium?.copyWith(color: p.gold),
          ),
        ),
        AppSpacing.gapSm,
        Text(title, style: context.text.titleMedium),
      ],
    );
  }
}

/// Dropdown-style field; opens a bottom sheet listing eligible barbers.
class _BarberField extends ConsumerWidget {
  const _BarberField({
    required this.barbers,
    required this.selected,
    required this.onSelect,
  });

  final List<Barber> barbers;
  final Barber? selected;
  final ValueChanged<Barber> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l10n = context.l10n;
    final inCart = ref.watch(cartProvider).map((i) => i.barber.id).toSet();

    Future<void> open() async {
      final picked = await showModalBottomSheet<Barber>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheet) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheet).height * 0.7,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: AppSpacing.screen.copyWith(bottom: AppSpacing.lg),
              children: [
                Text(l10n.chooseBarber, style: context.text.titleMedium),
                AppSpacing.gapSm,
                for (final b in barbers)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: BarberAvatar(
                      barber: b,
                      size: 48,
                      fontSize: 16,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(AppRadius.sm),
                      ),
                    ),
                    title: Text(b.name),
                    subtitle: Text(
                      inCart.contains(b.id)
                          ? '★ ${b.rating.toStringAsFixed(1)} · ${l10n.inYourCart}'
                          : '★ ${b.rating.toStringAsFixed(1)} · ${l10n.reviewsCount(b.ratingCount)}',
                    ),
                    trailing: b.id == selected?.id
                        ? Icon(Icons.check_circle_rounded, color: p.gold)
                        : null,
                    onTap: () => Navigator.pop(sheet, b),
                  ),
              ],
            ),
          ),
        ),
      );
      if (picked != null) onSelect(picked);
    }

    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.field,
        side: BorderSide(color: selected == null ? p.border : p.gold),
      ),
      child: InkWell(
        borderRadius: AppRadius.field,
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              if (selected != null)
                BarberAvatar(
                  barber: selected!,
                  size: 44,
                  fontSize: 15,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.sm),
                  ),
                )
              else
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.surfaceHigh,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppRadius.sm),
                    ),
                  ),
                  child: Icon(Icons.person_search_rounded, color: p.textMuted),
                ),
              AppSpacing.gapMd,
              Expanded(
                child: selected == null
                    ? Text(
                        l10n.selectBarberHint,
                        style: context.text.bodyMedium,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(selected!.name, style: context.text.titleSmall),
                          Text(
                            '★ ${selected!.rating.toStringAsFixed(1)}',
                            style: context.text.bodySmall?.copyWith(
                              color: p.gold,
                            ),
                          ),
                        ],
                      ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({
    required this.days,
    required this.today,
    required this.selected,
    required this.barber,
    required this.onSelect,
  });

  final List<DateTime> days;
  final DateTime today;
  final DateTime? selected;
  final Barber? barber;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screen,
        itemCount: days.length,
        separatorBuilder: (_, _) => AppSpacing.gapXs,
        itemBuilder: (_, i) {
          final d = days[i];
          final available = barber?.statusOn(d) == DayStatus.open;
          final isSelected =
              selected != null && DateUtils.isSameDay(d, selected);
          final fg = isSelected
              ? p.onGold
              : available
              ? p.textPrimary
              : p.textMuted;
          return GestureDetector(
            onTap: available ? () => onSelect(d) : null,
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
                    DateUtils.isSameDay(d, today)
                        ? context.l10n.today
                        : context.weekdayShort(d),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: context.text.labelSmall?.copyWith(color: fg),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${d.day}',
                    style: context.text.titleMedium?.copyWith(
                      color: fg,
                      decoration: barber != null && !available
                          ? TextDecoration.lineThrough
                          : null,
                    ),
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

/// Free times for [barber] on [day]: working hours minus breaks, minus slot
/// locks, minus the client's other cart items and bookings that day.
class _Slots extends ConsumerWidget {
  const _Slots({
    required this.service,
    required this.barber,
    required this.day,
    required this.selected,
    required this.onSelect,
  });

  final Service service;
  final Barber barber;
  final DateTime day;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(shopSettingsProvider).value;
    final step = settings?.slotStepMinutes ?? 15;
    final cart = ref.watch(cartProvider).where((i) => i.isOn(day)).toList();
    final mine = (ref.watch(myBookingsProvider).value ?? const <Booking>[])
        .where(
          (b) =>
              b.status == BookingStatus.confirmed &&
              DateUtils.isSameDay(b.startAt, day),
        )
        .map(
          (b) => TimeRange(
            b.startAt.hour * 60 + b.startAt.minute,
            b.endAt.hour * 60 + b.endAt.minute,
          ),
        );

    return AsyncValueView<List<TimeRange>>(
      value: ref.watch(barberBusyProvider((barber.id, day))),
      loading: const SizedBox(height: 80, child: LoadingView()),
      data: (locks) {
        final slots = SlotEngine.availableStarts(
          day: barber.workingHours.forWeekday(day.weekday),
          durationMinutes: service.durationMinutes,
          step: step,
          busy: [...locks, ...cart.map((i) => i.range), ...mine],
          earliestStart: DateUtils.isSameDay(day, DateTime.now())
              ? SlotEngine.earliestToday(
                  DateTime.now(),
                  leadMinutes: settings?.minLeadMinutes ?? 30,
                  step: step,
                )
              : null,
        );
        if (slots.isEmpty) {
          return EmptyView(
            icon: Icons.event_busy_rounded,
            title: l10n.noSlotsTitle,
            message: l10n.noSlotsMessage,
          );
        }
        final backToBack = {
          for (final i in cart)
            if (i.barber.id == barber.id) i.endMinute,
        };
        return SlotPicker(
          slots: slots,
          selected: selected,
          onSelect: onSelect,
          highlighted: backToBack,
        );
      },
    );
  }
}
