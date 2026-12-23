import 'dart:async';

import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import '../services/mission_service.dart';
import '../services/offline_queue.dart';

import 'actu/actu_screen.dart';
import 'missions/missions_screen.dart';
import 'report_public.dart';
import 'setting_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum _Tab { report, news, missions, profile }

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  _Tab _selected = _Tab.report;
  Timer? _timer;

  static const Map<_Tab, Widget> _screens = {
    _Tab.report: ReportPublic(),
    _Tab.news: ActuScreen(),
    _Tab.missions: MissionsScreen(),
    _Tab.profile: SettingScreen(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sync();
    MissionService.instance.load();
    // Pas de réseau à l'ouverture : on réessaie tant que l'application reste
    // ouverte.
    _timer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (OfflineQueue.instance.items.isNotEmpty) _sync();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _sync();
    if (MissionService.instance.isAgent) MissionService.instance.refresh();
  }

  Future<void> _sync() async {
    try {
      final before = OfflineQueue.instance.items.length;
      await OfflineQueue.instance.sync();
      if (MissionService.instance.isAgent &&
          OfflineQueue.instance.items.length != before) {
        await MissionService.instance.refresh();
      }
    } catch (e) {
      debugPrint('Synchronisation impossible: $e');
    }
  }

  NavigationDestination _destination(_Tab tab) => switch (tab) {
    _Tab.report => NavigationDestination(
      icon: const Icon(Icons.add_a_photo_outlined),
      selectedIcon: const Icon(Icons.add_a_photo_rounded),
      label: context.l10n.navReport,
    ),
    _Tab.news => NavigationDestination(
      icon: const Icon(Icons.dynamic_feed_outlined),
      selectedIcon: const Icon(Icons.dynamic_feed_rounded),
      label: context.l10n.navNews,
    ),
    _Tab.missions => NavigationDestination(
      icon: const Icon(Icons.assignment_outlined),
      selectedIcon: const Icon(Icons.assignment_rounded),
      label: context.l10n.navMissions,
    ),
    _Tab.profile => NavigationDestination(
      icon: const Icon(Icons.person_outline_rounded),
      selectedIcon: const Icon(Icons.person_rounded),
      label: context.l10n.navProfile,
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: MissionService.instance,
    builder: (context, _) => _scaffold(context),
  );

  Widget _scaffold(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // L'onglet Missions n'existe que pour les agents.
    final tabs = [
      for (final tab in _Tab.values)
        if (tab != _Tab.missions || MissionService.instance.isAgent) tab,
    ];
    final index = tabs.contains(_selected) ? tabs.indexOf(_selected) : 0;

    return Scaffold(
      // IndexedStack garde chaque onglet en vie : le profil n'est plus
      // rechargé à chaque clic sur « Profil ».
      body: IndexedStack(
        index: index,
        children: [
          for (final tab in tabs)
            KeyedSubtree(key: ValueKey(tab), child: _screens[tab]!),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => _selected = tabs[i]),
          destinations: [for (final tab in tabs) _destination(tab)],
        ),
      ),
    );
  }
}
