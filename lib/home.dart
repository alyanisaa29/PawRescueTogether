import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'theme.dart';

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
      (preferences) => preferences.getString('name'),
    );

    location = getRescueLocation();
  }

  void refreshLocation() {
    setState(() {
      location = getRescueLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 25),
          children: [
            // WELCOME BANNER
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: PawTheme.violet,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: PawTheme.violet.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome,',
                          style: TextStyle(
                            color: PawTheme.cream,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 4),

                        FutureBuilder<String?>(
                          future: name,
                          builder: (context, snapshot) {
                            final realName = snapshot.data?.trim() ?? '';

                            return Text(
                              realName.isEmpty ? 'Animal Lover!' : '$realName!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Every paw deserves a helping hand.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(
                      'assets/images/iconlogo.png',
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // CURRENT LOCATION
            const Text(
              'Your Location',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: PawTheme.ink,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: cardDecoration(),
              child: FutureBuilder<Position>(
                future: location,
                builder: (context, snapshot) {
                  final waiting =
                      snapshot.connectionState == ConnectionState.waiting;

                  final position = snapshot.data;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: PawTheme.mint.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(
                              Icons.my_location_rounded,
                              color: PawTheme.ink,
                              size: 24,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              waiting
                                  ? 'Finding location...'
                                  : position != null
                                  ? 'Location detected'
                                  : 'Location unavailable',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PawTheme.ink,
                                fontSize: 15,
                              ),
                            ),
                          ),

                          IconButton.filledTonal(
                            tooltip: 'Refresh location',
                            onPressed: waiting ? null : refreshLocation,
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      if (waiting)
                        const LinearProgressIndicator(color: PawTheme.violet)
                      else if (position != null)
                        Wrap(
                          spacing: 24,
                          runSpacing: 14,
                          children: [
                            coordinateItem(
                              'Latitude',
                              position.latitude.toStringAsFixed(6),
                            ),
                            coordinateItem(
                              'Longitude',
                              position.longitude.toStringAsFixed(6),
                            ),
                          ],
                        )
                      else
                        Text(
                          snapshot.error?.toString().replaceFirst(
                                'Bad state: ',
                                '',
                              ) ??
                              'Please enable GPS and try again.',
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // RESCUE MAP
            const Text(
              'Rescue Map',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: PawTheme.ink,
              ),
            ),

            const SizedBox(height: 4),

            const Text(
              'Explore reported animal cases around you.',
              style: TextStyle(fontSize: 13, color: Color(0xFF65586F)),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(13),
              decoration: cardDecoration(),
              child: Column(
                children: [
                  if (widget.mapPreview != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        height: 235,
                        width: double.infinity,
                        child: widget.mapPreview,
                      ),
                    ),

                  const SizedBox(height: 16),

                  const Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, color: Colors.blue, size: 13),
                          SizedBox(width: 6),
                          Text(
                            'Your location',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.pets_rounded,
                            color: PawTheme.violet,
                            size: 17,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Animal cases',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: widget.openMap,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        backgroundColor: PawTheme.violet,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.map_rounded),
                      label: const Text(
                        'Open Rescue Map',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // REUSABLE CARD DESIGN
  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: PawTheme.ink.withValues(alpha: 0.07),
          blurRadius: 16,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  // REUSABLE GPS COORDINATES
  Widget coordinateItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF74677D),
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: PawTheme.ink,
          ),
        ),
      ],
    );
  }
}
