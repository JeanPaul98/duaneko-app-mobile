import 'package:flutter/material.dart';

import 'actu/actu_screen.dart';
import 'actu/detail_actu_screen.dart';

import 'report_public.dart';
import 'setting_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedView = 0;

  void _onItemTapped(int index) {
    setState(() {
      selectedView = index;
    });
  }

  static const List<Widget> screens = <Widget>[
    // CreateReportScreen(),
    ReportPublic(),
    ActuScreen(),

    SettingScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: screens.elementAt(selectedView),
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.report),
              label: 'Signalements',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.newspaper),
              label: 'Actu',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Paramètres',
            ),
          ],
          currentIndex: selectedView,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
