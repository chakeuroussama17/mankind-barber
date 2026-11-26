import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/localized_text.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../application/booking_providers.dart';
import '../domain/order.dart';
import '../domain/payment.dart';

/// Ticket-style receipt shown after checkout (and from My bookings).
class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({
    super.key,
    required this.orderId,
    this.justBooked = false,
  });

  final String orderId;
  final bool justBooked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.receipt),
        leading: CloseButton(onPressed: () => context.go(Routes.home)),
        actions: const [AppBarLogo()],
      ),
      body: AsyncValueView<BookingOrder?>(
        value: ref.watch(orderProvider(orderId)),
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        data: (order) => order == null
            ? EmptyView(
                icon: Icons.receipt_long_outlined,
                title: l10n.orderNotFound,
              )
            : _Receipt(order: order, justBooked: justBooked),
      ),
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.order, required this.justBooked});

  final BookingOrder order;
  final bool justBooked;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;

    return ListView(
      padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xl),
      children: [
        if (justBooked) ...[
          const _SuccessBadge(),
          AppSpacing.gapSm,
          Text(
            l10n.bookingConfirmed,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          AppSpacing.gapLg,
        ],
        // Ticket
        Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: p.border),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    const ShopLogo(height: 48),
                    AppSpacing.gapMd,
                    Text(l10n.receiptCode, style: context.text.bodySmall),
                    AppSpacing.gapXs,
                    InkWell(
                      borderRadius: AppRadius.card,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: order.code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.codeCopied)),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                order.code,
                                style: context.text.headlineMedium?.copyWith(
                                  color: p.gold,
                                  letterSpacing: 2,
                                ),
                              ),
                              AppSpacing.gapXs,
                              Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: p.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    AppSpacing.gapMd,
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: p.textPrimary,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(AppRadius.sm),
                        ),
                      ),
                      child: QrImageView(
                        data: order.code,
                        size: 148,
                        padding: EdgeInsets.zero,
                        eyeStyle: QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: p.background,
                        ),
                        dataModuleStyle: QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: p.background,
                        ),
                      ),
                    ),
                    AppSpacing.gapMd,
                    Text(
                      l10n.showCodeHint,
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              _TicketDivider(color: p.border, notch: p.background),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    for (final item in order.items) ...[
                      _ItemRow(item: item, lang: lang),
                      AppSpacing.gapMd,
                    ],
                    const Divider(),
                    AppSpacing.gapSm,
                    _kv(
                      context,
                      l10n.totalDuration,
                      context.duration(order.totalMinutes),
                    ),
                    if (order.discountCents > 0) ...[
                      _kv(
                        context,
                        l10n.subtotal,
                        context.money(order.subtotalCents),
                      ),
                      _kv(
                        context,
                        l10n.voucherDiscount(order.voucherPercent ?? 0),
                        '−${context.money(order.discountCents)}',
                        style: context.text.bodyMedium?.copyWith(
                          color: p.success,
                        ),
                      ),
                    ],
                    _kv(
                      context,
                      l10n.total,
                      context.money(order.totalCents),
                      style: context.text.titleMedium?.copyWith(color: p.gold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AppSpacing.gapMd,
        if (order.paymentMethod == PaymentMethod.cashAtShop)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: p.goldSoft,
              borderRadius: AppRadius.card,
            ),
            child: Row(
              children: [
                Icon(Icons.payments_outlined, color: p.gold),
                AppSpacing.gapSm,
                Expanded(
                  child: Text(
                    l10n.payCashAmount(context.money(order.totalCents)),
                    style: context.text.bodyMedium?.copyWith(
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        AppSpacing.gapLg,
        PrimaryButton(
          label: l10n.viewMyBookings,
          onPressed: () => context.go(Routes.bookings),
        ),
        AppSpacing.gapSm,
        SecondaryButton(
          label: l10n.backToHome,
          onPressed: () => context.go(Routes.home),
        ),
      ],
    );
  }

  Widget _kv(BuildContext context, String k, String v, {TextStyle? style}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          children: [
            Expanded(child: Text(k, style: style ?? context.text.bodyMedium)),
            Text(v, style: style ?? context.text.bodyMedium),
          ],
        ),
      );
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.lang});

  final OrderItem item;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: p.surfaceHigh,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
          ),
          child: Column(
            children: [
              Text(
                Formatters.clock(item.startAt),
                style: context.text.labelMedium?.copyWith(color: p.gold),
              ),
              Text('${item.startAt.day}', style: context.text.titleMedium),
            ],
          ),
        ),
        AppSpacing.gapMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(item.serviceName),
                style: context.text.titleSmall,
              ),
              Text(
                context.l10n.withBarber(item.barberName),
                style: context.text.bodySmall,
              ),
              Text(
                '${Formatters.longDate(item.startAt, lang)} · '
                '${Formatters.clock(item.startAt)}–${Formatters.clock(item.endAt)}',
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
        Text(context.money(item.priceCents), style: context.text.titleSmall),
      ],
    );
  }
}

/// Dashed line with half-circle notches, like a torn ticket.
class _TicketDivider extends StatelessWidget {
  const _TicketDivider({required this.color, required this.notch});

  final Color color;
  final Color notch;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (_, c) {
                final count = (c.maxWidth / 12).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < count; i++)
                      Container(width: 6, height: 1.5, color: color),
                  ],
                );
              },
            ),
          ),
          for (final left in [true, false])
            Positioned(
              left: left ? -11 : null,
              right: left ? null : -11,
              top: 0,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(color: notch, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}

/// Gold check that pops in.
class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: AppDurations.slow,
        curve: Curves.elasticOut,
        builder: (_, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: p.goldSoft,
            border: Border.all(color: p.gold, width: 2),
          ),
          child: Icon(Icons.check_rounded, size: 42, color: p.gold),
        ),
      ),
    );
  }
}
