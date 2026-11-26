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
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../catalog/presentation/widgets/catalog_widgets.dart';
import '../application/booking_providers.dart';
import '../data/booking_repository.dart';
import '../domain/cart_item.dart';
import '../domain/payment.dart';
import '../../loyalty/application/loyalty_providers.dart';
import '../../loyalty/domain/loyalty_rules.dart';
import '../../loyalty/presentation/voucher_widgets.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  PaymentMethod _method = PaymentMethod.cashAtShop;
  String? _voucherId;

  /// Items whose slot was taken during a failed checkout.
  final _conflicts = <String>{};

  Future<void> _checkout() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final voucher = ref
        .read(usableVouchersProvider)
        .where((v) => v.id == _voucherId)
        .firstOrNull;
    final orderId = await ref
        .read(checkoutControllerProvider.notifier)
        .checkout(_method, voucher: voucher);
    if (!mounted) return;
    if (orderId != null) {
      context.pushReplacement(Routes.receipt(orderId, justBooked: true));
      return;
    }
    final error = ref.read(checkoutControllerProvider).error;
    final (message, itemId) = switch (error) {
      SlotTakenException(:final cartItemId) => (
        l10n.slotTakenError,
        cartItemId,
      ),
      SlotInPastException(:final cartItemId) => (
        l10n.slotPastError,
        cartItemId,
      ),
      VoucherUnavailableException() => (l10n.voucherUnavailable, null),
      _ => (l10n.errorGeneric, null),
    };
    if (itemId != null) setState(() => _conflicts.add(itemId));
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = ref.watch(cartProvider);
    final totals = ref.watch(cartTotalsProvider);
    final busy = ref.watch(checkoutControllerProvider).isLoading;
    final vouchers = ref.watch(usableVouchersProvider);
    final voucher = vouchers.where((v) => v.id == _voucherId).firstOrNull;
    final discount = voucher == null
        ? 0
        : LoyaltyRules.discountCents(totals.cents, voucher.percent);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.yourCart),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: busy ? null : ref.read(cartProvider.notifier).clear,
              child: Text(l10n.clearCart),
            ),
          const AppBarLogo(),
        ],
      ),
      body: AnimatedSwitcher(
        duration: AppDurations.medium,
        child: items.isEmpty
            ? EmptyView(
                key: const ValueKey('empty'),
                icon: Icons.shopping_bag_outlined,
                title: l10n.cartEmptyTitle,
                message: l10n.cartEmptyMessage,
                action: SizedBox(
                  width: 220,
                  child: PrimaryButton(
                    label: l10n.browseServices,
                    onPressed: () => context.go(Routes.home),
                  ),
                ),
              )
            : ListView(
                key: const ValueKey('list'),
                padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xl),
                children: [
                  for (final item in items) ...[
                    _CartItemCard(
                      item: item,
                      conflict: _conflicts.contains(item.id),
                      onRemove: busy
                          ? null
                          : () {
                              _conflicts.remove(item.id);
                              ref.read(cartProvider.notifier).remove(item.id);
                            },
                    ),
                    AppSpacing.gapSm,
                  ],
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => context.go(Routes.home),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.addAnotherService),
                  ),
                  AppSpacing.gapLg,
                  if (vouchers.isNotEmpty) ...[
                    Text(l10n.applyVoucher, style: context.text.titleMedium),
                    AppSpacing.gapSm,
                    for (final v in vouchers) ...[
                      VoucherTicket(
                        voucher: v,
                        selected: v.id == _voucherId,
                        onTap: busy
                            ? null
                            : () => setState(
                                () => _voucherId = _voucherId == v.id
                                    ? null
                                    : v.id,
                              ),
                      ),
                      AppSpacing.gapXs,
                    ],
                    AppSpacing.gapLg,
                  ],
                  Text(l10n.summary, style: context.text.titleMedium),
                  AppSpacing.gapSm,
                  _SummaryCard(
                    cents: totals.cents,
                    minutes: totals.minutes,
                    discountCents: discount,
                    voucherPercent: voucher?.percent,
                    hasVouchers: vouchers.isNotEmpty,
                  ),
                  AppSpacing.gapLg,
                  Text(l10n.paymentMethod, style: context.text.titleMedium),
                  AppSpacing.gapSm,
                  _PaymentOptions(
                    selected: _method,
                    onChanged: (m) => setState(() => _method = m),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: items.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.md),
              child: PrimaryButton(
                label: l10n.confirmBooking(
                  context.money(totals.cents - discount),
                ),
                loading: busy,
                onPressed: _checkout,
              ),
            ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.conflict,
    required this.onRemove,
  });

  final CartItem item;
  final bool conflict;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return AnimatedContainer(
      duration: AppDurations.medium,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: conflict ? p.danger : p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BarberAvatar(
            barber: item.barber,
            size: 56,
            fontSize: 18,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
          ),
          AppSpacing.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(item.service.name),
                  style: context.text.titleSmall,
                ),
                Text(
                  l10n.withBarber(item.barber.name),
                  style: context.text.bodySmall,
                ),
                AppSpacing.gapXs,
                Row(
                  children: [
                    Icon(Icons.event_rounded, size: 16, color: p.gold),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        '${Formatters.longDate(item.date, lang)} · '
                        '${Formatters.timeOfDay(item.startMinute)}–'
                        '${Formatters.timeOfDay(item.endMinute)}',
                        style: context.text.bodySmall?.copyWith(
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (conflict) ...[
                  AppSpacing.gapXs,
                  Text(
                    l10n.slotTakenError,
                    style: context.text.bodySmall?.copyWith(color: p.danger),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                context.money(item.priceCents),
                style: context.text.titleSmall?.copyWith(color: p.gold),
              ),
              IconButton(
                tooltip: l10n.remove,
                visualDensity: VisualDensity.compact,
                onPressed: onRemove,
                icon: Icon(Icons.delete_outline_rounded, color: p.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.cents,
    required this.minutes,
    this.discountCents = 0,
    this.voucherPercent,
    this.hasVouchers = false,
  });

  final int cents;
  final int minutes;
  final int discountCents;
  final int? voucherPercent;
  final bool hasVouchers;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    Widget row(String label, String value, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style ?? context.text.bodyMedium)),
          Text(value, style: style ?? context.text.bodyMedium),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            row(l10n.subtotal, context.money(cents)),
            row(l10n.totalDuration, context.duration(minutes)),
            if (discountCents > 0)
              row(
                l10n.voucherDiscount(voucherPercent ?? 0),
                '−${context.money(discountCents)}',
                style: context.text.bodyMedium?.copyWith(color: p.success),
              )
            else if (!hasVouchers)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                child: Row(
                  children: [
                    Icon(
                      Icons.local_offer_outlined,
                      size: 16,
                      color: p.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        l10n.noVouchersYetHint,
                        style: context.text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: AppSpacing.lg),
            row(
              l10n.total,
              context.money(cents - discountCents),
              style: context.text.titleMedium?.copyWith(color: p.gold),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentOptions extends StatelessWidget {
  const _PaymentOptions({required this.selected, required this.onChanged});

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;

    Widget option(
      PaymentMethod m,
      IconData icon,
      String title,
      String subtitle,
    ) {
      final isSelected = m == selected;
      return Opacity(
        opacity: m.available ? 1 : 0.5,
        child: Material(
          color: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.card,
            side: BorderSide(color: isSelected ? p.gold : p.border),
          ),
          child: InkWell(
            borderRadius: AppRadius.card,
            onTap: m.available ? () => onChanged(m) : null,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(icon, color: isSelected ? p.gold : p.textSecondary),
                  AppSpacing.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.text.titleSmall),
                        Text(subtitle, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isSelected ? p.gold : p.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        option(
          PaymentMethod.cashAtShop,
          Icons.payments_outlined,
          l10n.payAtShop,
          l10n.payAtShopSubtitle,
        ),
        AppSpacing.gapSm,
        option(
          PaymentMethod.online,
          Icons.credit_card_rounded,
          l10n.payOnline,
          l10n.comingSoon,
        ),
      ],
    );
  }
}
