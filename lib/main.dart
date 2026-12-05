import 'package:flutter/material.dart';

import 'theme.dart';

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
      home: const PawRescueHome(),
    );
  }
}

class PawRescueHome extends StatefulWidget {
  const PawRescueHome({super.key});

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
        children: const [
          Center(child: Text('Home')),
          Center(child: Text('Rescue Map')),
          Center(child: Text('Report an Animal')),
          Center(child: Text('My Profile')),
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
