import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/brand.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/application/session.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/barber.dart';
import '../../catalog/domain/working_hours.dart';
import '../data/staff_repository.dart';

/// Weekly hours, breaks and days off for one barber. Barbers edit their
/// own; the admin can open it for any barber via [barberId].
class HoursScreen extends ConsumerWidget {
  const HoursScreen({super.key, this.barberId});

  final String? barberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = barberId ?? ref.watch(currentUserProvider).value?.barberId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.workingHours),
          actions: const [AppBarLogo()],
        ),
        body: EmptyView(
          icon: Icons.link_off_rounded,
          title: l10n.noBarberProfile,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.workingHours),
        actions: const [AppBarLogo()],
      ),
      body: AsyncValueView<Barber?>(
        value: ref.watch(barberProvider(id)),
        onRetry: () => ref.invalidate(barberProvider(id)),
        data: (b) => b == null
            ? EmptyView(
                icon: Icons.person_off_outlined,
                title: l10n.barberNotFound,
              )
            // Keyed so the editor resets if the profile changes underneath.
            : _HoursEditor(key: ValueKey(b.id), barber: b),
      ),
    );
  }
}

class _DayDraft {
  _DayDraft({
    required this.open,
    required this.start,
    required this.end,
    required this.breaks,
  });

  factory _DayDraft.from(DaySchedule d) => _DayDraft(
    open: d.isOpen,
    start: d.hours?.start ?? 10 * 60,
    end: d.hours?.end ?? 19 * 60,
    breaks: [...d.breaks],
  );

  bool open;
  int start;
  int end;
  List<TimeRange> breaks;

  bool get valid =>
      !open ||
      (end > start &&
          breaks.every(
            (b) => b.start >= start && b.end <= end && b.end > b.start,
          ));

  Map<String, dynamic> toMap() => open
      ? {
          'open': true,
          'start': Formatters.timeOfDay(start),
          'end': Formatters.timeOfDay(end),
          'breaks': [
            for (final b in breaks)
              {
                'start': Formatters.timeOfDay(b.start),
                'end': Formatters.timeOfDay(b.end),
              },
          ],
        }
      : {'open': false};
}

class _HoursEditor extends ConsumerStatefulWidget {
  const _HoursEditor({super.key, required this.barber});

  final Barber barber;

  @override
  ConsumerState<_HoursEditor> createState() => _HoursEditorState();
}

class _HoursEditorState extends ConsumerState<_HoursEditor> {
  late final Map<int, _DayDraft> _days = {
    for (var wd = 1; wd <= 7; wd++)
      wd: _DayDraft.from(widget.barber.workingHours.forWeekday(wd)),
  };
  late final List<String> _daysOff = (widget.barber.daysOff.toList()..sort());
  bool _saving = false;
  bool _dirty = false;

  void _touch(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  Future<int?> _pickTime(int initial) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t == null) return null;
    // Snap to 15-minute blocks so slots line up.
    return ((t.hour * 60 + t.minute) ~/ 15) * 15;
  }

  Future<void> _addBreak(_DayDraft d) async {
    final start = await _pickTime(13 * 60);
    if (start == null) return;
    final end = await _pickTime(start + 60);
    if (end == null || end <= start) return;
    _touch(
      () =>
          d.breaks = [...d.breaks, TimeRange(start, end)]
            ..sort((a, b) => a.start.compareTo(b.start)),
    );
  }

  Future<void> _addDayOff() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDate: now,
    );
    if (picked == null) return;
    final key = Formatters.dateKey(picked);
    if (_daysOff.contains(key)) return;
    _touch(
      () => _daysOff
        ..add(key)
        ..sort(),
    );
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (_days.values.any((d) => !d.valid)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.invalidHours)));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(staffRepositoryProvider)
          .updateSchedule(
            widget.barber.id,
            workingHours: {
              for (final e in _days.entries) '${e.key}': e.value.toMap(),
            },
            daysOff: _daysOff,
          );
      _dirty = false;
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final today = DateUtils.dateOnly(DateTime.now());
    final upcomingOff = _daysOff.where((k) {
      final d = DateTime.tryParse(k);
      return d != null && !d.isBefore(today);
    }).toList();

    Widget timeButton(int minute, ValueChanged<int> onPicked) => OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(72, 36),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
      onPressed: () async {
        final v = await _pickTime(minute);
        if (v != null) _touch(() => onPicked(v));
      },
      child: Text(Formatters.timeOfDay(minute)),
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: AppSpacing.screen.copyWith(bottom: AppSpacing.xl),
            children: [
              Text(widget.barber.name, style: context.text.titleLarge),
              AppSpacing.gapMd,
              for (var wd = 1; wd <= 7; wd++) ...[
                Builder(
                  builder: (context) {
                    final d = _days[wd]!;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.xs,
                          AppSpacing.xs,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    DateFormat.EEEE(
                                      lang,
                                    ).format(DateTime(2024, 1, wd)),
                                    style: context.text.titleSmall,
                                  ),
                                ),
                                if (!d.open)
                                  Text(
                                    l10n.closedDay,
                                    style: context.text.bodySmall,
                                  ),
                                Switch(
                                  value: d.open,
                                  activeThumbColor: p.gold,
                                  onChanged: (v) => _touch(() => d.open = v),
                                ),
                              ],
                            ),
                            if (d.open) ...[
                              Row(
                                children: [
                                  timeButton(d.start, (v) => d.start = v),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: AppSpacing.xs,
                                    ),
                                    child: Text('–'),
                                  ),
                                  timeButton(d.end, (v) => d.end = v),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: l10n.addBreak,
                                    onPressed: () => _addBreak(d),
                                    icon: Icon(
                                      Icons.more_time_rounded,
                                      color: p.gold,
                                    ),
                                  ),
                                ],
                              ),
                              if (!d.valid)
                                Text(
                                  l10n.invalidHours,
                                  style: context.text.bodySmall?.copyWith(
                                    color: p.danger,
                                  ),
                                ),
                              if (d.breaks.isNotEmpty)
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  children: [
                                    for (final br in d.breaks)
                                      InputChip(
                                        avatar: Icon(
                                          Icons.free_breakfast_outlined,
                                          size: 16,
                                          color: p.textSecondary,
                                        ),
                                        label: Text(
                                          '${Formatters.timeOfDay(br.start)}–${Formatters.timeOfDay(br.end)}',
                                        ),
                                        onDeleted: () => _touch(
                                          () => d.breaks = d.breaks
                                              .where((x) => x != br)
                                              .toList(),
                                        ),
                                      ),
                                  ],
                                ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
                AppSpacing.gapXs,
              ],
              AppSpacing.gapLg,
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.daysOffTitle,
                      style: context.text.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addDayOff,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.addDayOff),
                  ),
                ],
              ),
              if (upcomingOff.isEmpty)
                Text(l10n.noDaysOff, style: context.text.bodyMedium)
              else
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final k in upcomingOff)
                      InputChip(
                        avatar: Icon(
                          Icons.beach_access_outlined,
                          size: 16,
                          color: p.warning,
                        ),
                        label: Text(
                          Formatters.longDate(DateTime.parse(k), lang),
                        ),
                        onDeleted: () => _touch(() => _daysOff.remove(k)),
                      ),
                  ],
                ),
            ],
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            96,
          ),
          child: PrimaryButton(
            label: l10n.save,
            loading: _saving,
            icon: const Icon(Icons.save_outlined, size: 20),
            onPressed: _dirty ? _save : null,
          ),
        ),
      ],
    );
  }
}
