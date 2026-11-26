import 'package:flutter/material.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';

/// Time chips grouped into Morning / Afternoon / Evening.
/// Slots in [highlighted] get a "Back-to-back" tag.
class SlotPicker extends StatelessWidget {
  const SlotPicker({
    super.key,
    required this.slots,
    required this.selected,
    required this.onSelect,
    this.highlighted = const {},
  });

  final List<int> slots;
  final int? selected;
  final ValueChanged<int> onSelect;
  final Set<int> highlighted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = [
      (l10n.morning, slots.where((s) => s < 12 * 60).toList()),
      (
        l10n.afternoon,
        slots.where((s) => s >= 12 * 60 && s < 17 * 60).toList(),
      ),
      (l10n.evening, slots.where((s) => s >= 17 * 60).toList()),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, group) in groups)
          if (group.isNotEmpty) ...[
            Text(label, style: context.text.labelLarge),
            AppSpacing.gapXs,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final s in group)
                  _SlotChip(
                    minute: s,
                    selected: s == selected,
                    highlighted: highlighted.contains(s),
                    onTap: () => onSelect(s),
                  ),
              ],
            ),
            AppSpacing.gapMd,
          ],
      ],
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.minute,
    required this.selected,
    required this.highlighted,
    required this.onTap,
  });

  final int minute;
  final bool selected;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          width: 76,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: selected
                ? p.gold
                : highlighted
                ? p.goldSoft
                : p.surface,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
            border: Border.all(
              color: selected || highlighted ? p.gold : p.border,
            ),
          ),
          child: Column(
            children: [
              Text(
                Formatters.timeOfDay(minute),
                style: context.text.labelLarge?.copyWith(
                  color: selected ? p.onGold : p.textPrimary,
                ),
              ),
              if (highlighted)
                Text(
                  context.l10n.backToBack,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: context.text.labelSmall?.copyWith(
                    fontSize: 9,
                    color: selected ? p.onGold : p.gold,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
