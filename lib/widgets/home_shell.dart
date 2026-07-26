import 'package:flutter/material.dart';

import '../core/l10n/app_localizations.dart';
import '../core/routes/app_routes.dart';
import '../features/cargo/cargo_list_screen.dart';
import '../features/navigation/map_screen.dart';
import '../features/profile/profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _screens = [
    CargoListScreen(),
    MapScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      drawer: _AppDrawer(),
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.local_shipping_outlined),
            selectedIcon: const Icon(Icons.local_shipping),
            label: l10n.cargo,
          ),
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            selectedIcon: const Icon(Icons.map),
            label: l10n.map,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                l10n.appTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          _drawerItem(context, Icons.smart_toy_outlined, l10n.aiChat, AppRoutes.chat),
          _drawerItem(context, Icons.document_scanner_outlined, l10n.scanDocument, AppRoutes.scan),
          _drawerItem(context, Icons.description_outlined, l10n.contracts, AppRoutes.contracts),
          _drawerItem(context, Icons.payment_outlined, l10n.payments, AppRoutes.payments),
          _drawerItem(context, Icons.card_membership_outlined, l10n.subscription, AppRoutes.subscription),
          _drawerItem(context, Icons.card_giftcard_outlined, l10n.referrals, AppRoutes.referrals),
          const Divider(),
          _drawerItem(context, Icons.settings_outlined, l10n.settings, AppRoutes.settings),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) =>
      ListTile(
        leading: Icon(icon),
        title: Text(title),
        onTap: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, route);
        },
      );
}
