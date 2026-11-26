import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/pill_nav_bar.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';

/// Shell for barbers and admins. The Admin tab is only shown to admins;
/// the router also blocks `/admin` for barbers.
class StaffShell extends ConsumerWidget {
  const StaffShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  // Branch indexes, matching the order in app_router.dart.
  static const _agenda = 0, _schedule = 1, _admin = 2, _profile = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isAdmin = ref.watch(sessionProvider).role == UserRole.admin;

    final entries = <(int, PillNavItem)>[
      (
        _agenda,
        PillNavItem(
          icon: Icons.event_note_outlined,
          activeIcon: Icons.event_note_rounded,
          label: l10n.navAgenda,
        ),
      ),
      (
        _schedule,
        PillNavItem(
          icon: Icons.schedule_outlined,
          activeIcon: Icons.schedule_rounded,
          label: l10n.navSchedule,
        ),
      ),
      if (isAdmin)
        (
          _admin,
          PillNavItem(
            icon: Icons.admin_panel_settings_outlined,
            activeIcon: Icons.admin_panel_settings_rounded,
            label: l10n.navAdmin,
          ),
        ),
      (
        _profile,
        PillNavItem(
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          label: l10n.navProfile,
        ),
      ),
    ];

    final navIndex = entries.indexWhere((e) => e.$1 == shell.currentIndex);

    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: PillNavBar(
        currentIndex: navIndex < 0 ? 0 : navIndex,
        items: [for (final e in entries) e.$2],
        onTap: (i) {
          final branch = entries[i].$1;
          shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
        },
      ),
    );
  }
}
