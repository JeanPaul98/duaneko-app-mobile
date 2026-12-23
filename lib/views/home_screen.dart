import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

import 'actu/actu_screen.dart';
import 'report_public.dart';
import 'setting_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedView = 0;

  static const List<Widget> screens = <Widget>[
    ReportPublic(),
    ActuScreen(),
    SettingScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      // IndexedStack garde chaque onglet en vie : le profil n'est plus
      // rechargé à chaque clic sur « Profil ».
      body: IndexedStack(index: selectedView, children: screens),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: selectedView,
          onDestinationSelected: (index) =>
              setState(() => selectedView = index),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.add_a_photo_outlined),
              selectedIcon: const Icon(Icons.add_a_photo_rounded),
              label: context.l10n.navReport,
            ),
            NavigationDestination(
              icon: const Icon(Icons.dynamic_feed_outlined),
              selectedIcon: const Icon(Icons.dynamic_feed_rounded),
              label: context.l10n.navNews,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: context.l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
