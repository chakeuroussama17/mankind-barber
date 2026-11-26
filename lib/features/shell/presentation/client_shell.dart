import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/pill_nav_bar.dart';
import '../../booking/presentation/widgets/cart_widgets.dart';

/// Client tabs: Home, Bookings, Favourites, Profile. The cart bar floats
/// above the nav whenever the cart has items.
class ClientShell extends StatelessWidget {
  const ClientShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CartBar(),
          PillNavBar(
            currentIndex: shell.currentIndex,
            onTap: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            items: [
              PillNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: l10n.navHome,
              ),
              PillNavItem(
                icon: Icons.event_note_outlined,
                activeIcon: Icons.event_note_rounded,
                label: l10n.navBookings,
              ),
              PillNavItem(
                icon: Icons.favorite_border_rounded,
                activeIcon: Icons.favorite_rounded,
                label: l10n.navFavorites,
              ),
              PillNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: l10n.navProfile,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
