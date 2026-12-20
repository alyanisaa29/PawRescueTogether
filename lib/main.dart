import 'package:flutter/material.dart';

import 'theme.dart';
import 'session_gate.dart';
import 'profile.dart';
import 'home.dart';
import 'map.dart'; //for mapping
import 'report.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paw Rescue',
      debugShowCheckedModeBanner: false,
      theme: PawTheme.light,
      home: SessionGate(
  homeBuilder: (onLogout) => PawRescueHome(
    onLogout: onLogout,
  ),
),
    );
  }
}

class PawRescueHome extends StatefulWidget {
  final VoidCallback onLogout;

  const PawRescueHome({
    super.key,
    required this.onLogout,
  });

  @override
  State<PawRescueHome> createState() => _PawRescueHomeState();
}

class _PawRescueHomeState extends State<PawRescueHome> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paw Rescue')),
      body: IndexedStack(
        index: selectedTab,
        children: [
          HomeScreen(
            openMap: () => setState(() => selectedTab = 1),
            mapPreview: GestureDetector(
            onTap: () => setState(() => selectedTab = 1),
            child: RescueMapScreen(
              active: selectedTab == 0,
              previewOnly: true,
            ),
            ),
          ),
          RescueMapScreen(active: selectedTab == 1),
          ReportScreen(active: selectedTab == 2),
          ProfileScreen(onLogout: widget.onLogout),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.map), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.pets), label: 'Report'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
