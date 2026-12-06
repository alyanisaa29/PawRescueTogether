import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.openMap, this.mapPreview});

  final VoidCallback openMap;
  final Widget? mapPreview;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<String?> name;
  late Future<Position> location;

  @override
  void initState() {
    super.initState();
    name = SharedPreferences.getInstance().then(
      (preferences) => preferences.getString('name')
    );
    location = getRescueLocation();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FutureBuilder<String?>(
          future: name,
          builder: (context, snapshot) {
            final realName = snapshot.data?.trim() ?? '';
            return Text(
              realName.isEmpty ? 'Welcome' : 'Welcome, $realName',
              style: textTheme.headlineMedium,
            );
          },
        ),

        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FutureBuilder<Position>(
              future: location,
              builder: (context, snapshot) {
                final waiting = snapshot.connectionState == ConnectionState.waiting;
                final position = snapshot.data;

                String message;
                if (waiting) {
                  message = 'Finding your location...';
                } else if (position != null) {
                  message = 'Latitude: ${position.latitude.toStringAsFixed(6)}\n'' Longitude: ${position.longitude.toStringAsFixed(6)}';
                } else {
                  message = '${snapshot.error}';
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Location',
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(message),
                    TextButton.icon(
                      onPressed: waiting ? null :() {
                        setState(() =>
                          location = getRescueLocation()
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh Location'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 12),
        if (widget.mapPreview != null) ...[
          SizedBox(height: 200, child: widget.mapPreview),
          const Wrap(
            spacing: 16,
            children: [
              Text('● Your Location'),
              Text('📍 Animal Cases Nearby'),
            ],
          ),
        ],

        OutlinedButton.icon(
          onPressed: widget.openMap,
          icon: const Icon(Icons.map_outlined),
          label: const Text('Open Rescue Map'),
        ),
      ],
    );
  }
}
