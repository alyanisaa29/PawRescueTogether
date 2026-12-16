import 'dart:async'; // Needed for Timer (auto-refresh every 15 seconds)
import 'dart:convert'; // Needed for jsonDecode() to turn raw API text into Dart Maps/Lists

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; // OpenStreetMap widget
import 'package:geolocator/geolocator.dart'; // Reads the phone's GPS coordinates
import 'package:http/http.dart'
    as http; // Sends HTTP GET requests to Laravel API
import 'package:latlong2/latlong.dart'; // Provides LatLng(latitude, longitude) for OSM

import 'config.dart'; // Imports `baseUrl` (PAW_API_URL) and `getRescueLocation()`

// ============================================================================
// 1. DATA MODEL: Represents a single Animal Rescue Case from Laravel's JSON
// ============================================================================
class RescueCase {
  const RescueCase({
    required this.id,
    required this.animalType,
    required this.category,
    required this.description,
    required this.status,
    required this.latitude,
    required this.longitude,
    this.reportedBy,
    this.username,
    this.reportedAt,
    this.photoUrl,
  });

  final int id;
  final String animalType;
  final String category;
  final String description;
  final String status;
  final double latitude;
  final double longitude;
  final String? reportedBy;
  final String? username;
  final String? reportedAt;
  final String? photoUrl;

  // Helper getter that converts raw latitude & longitude doubles into a LatLng object
  LatLng get point => LatLng(latitude, longitude);

  // Factory-style parser: converts one JSON object from `/api/reports` into a RescueCase.
  // Returns `null` if the report has no GPS coordinates so the map doesn't crash.
  static RescueCase? fromJson(Map<String, dynamic> json) {
    final lat = (json['latitude'] as num?)?.toDouble();
    final lng = (json['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;

    return RescueCase(
      id: (json['id'] as num?)?.toInt() ?? 0,
      animalType: json['animal_type']?.toString() ?? 'Unknown',
      category: json['category']?.toString() ?? 'Other',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'New',
      latitude: lat,
      longitude: lng,
      reportedBy: json['reported_by']?.toString(),
      username: json['username']?.toString(),
      reportedAt: json['reported_at']?.toString(),
      photoUrl: json['photo_url']?.toString(),
    );
  }
}

// ============================================================================
// 2. WIDGET DEFINITION: Used both as the full Map tab AND the Home mini-preview
// ============================================================================
class RescueMapScreen extends StatefulWidget {
  const RescueMapScreen({
    super.key,
    required this.active, // True when this tab is currently visible on screen
    this.previewOnly = false, // True when embedded as a small non-interactive preview on HomeScreen
  });

  final bool active;
  final bool previewOnly;

  @override
  State<RescueMapScreen> createState() => _RescueMapScreenState();
}

class _RescueMapScreenState extends State<RescueMapScreen> {
  // Fallback center coordinates (UiTM Jasin) used before GPS finishes locking on
  static const LatLng _defaultCenter = LatLng(2.3116, 102.4306);

  // Controller used to programmatically pan/zoom the map camera (e.g., Recenter GPS button)
  final MapController _mapController = MapController();

  // Background timer for polling the Laravel API automatically
  Timer? _autoRefreshTimer;

  // State variables
  List<RescueCase> _cases = const []; // All cases downloaded from Laravel
  Position? _userPosition; // User's current GPS position (for the blue dot)
  String _selectedCategory = 'All'; // Active category filter
  String _selectedStatus = 'All'; // Active status filter
  bool _loadingCases = false; // Shows spinner on Refresh button while fetching
  bool _locating = false; // Shows spinner on GPS button while finding location
  bool _showLegend = true; // Toggles expanding/collapsing the legend box
  bool _centeredOnce = false; // Prevents auto-refresh from jerking the camera away while user pans
  String? _error; // Holds network/API error message if Laravel is unreachable

  // Filter options matching ReportScreen categories & Laravel statuses
  static const List<String> _categories = [
    'All',
    'Injured',
    'Abandoned',
    'Trapped',
    'Lost Pet',
    'Suspected Cruelty',
    'Wildlife',
  ];

  static const List<String> _statuses = [
    'All',
    'New',
    'Rescue in Progress',
    'Rescued',
  ];

  @override
  void initState() {
    super.initState();
    // 1. Immediately get GPS location + download animal cases when screen loads
    _refreshAll(moveCamera: true);
    // 2. Start 15-second auto-refresh timer
    _startAutoRefresh();
  }

  @override
  void didUpdateWidget(covariant RescueMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Whenever the user switches TO the Map tab from another tab (e.g. after submitting a report),
    // automatically fetch fresh cases so the new pin appears right away.
    if (widget.active && !oldWidget.active) {
      _refreshAll(moveCamera: !_centeredOnce);
    }
  }

  @override
  void dispose() {
    // Always cancel timers and controllers when the widget is destroyed to prevent memory leaks
    _autoRefreshTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  // ============================================================================
  // 3. NETWORK & GPS LOGIC: Connects Flutter to Laravel API & Phone GPS
  // ============================================================================

  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    // Every 15 seconds, silently fetch `/api/reports` in the background.
    // If the admin changes a case status on the web dashboard, the pin color updates on the phone!
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && widget.active && !_loadingCases) {
        _fetchCases(silent: true);
      }
    });
  }

  Future<void> _refreshAll({bool moveCamera = false}) async {
    // Run GPS lookup and API fetch in parallel for faster loading
    await Future.wait([_fetchLocation(moveCamera: moveCamera), _fetchCases()]);
  }

  // Uses `getRescueLocation()` from config.dart to get the phone's live GPS
  Future<void> _fetchLocation({bool moveCamera = false}) async {
    if (_locating) return;
    setState(() => _locating = true);

    try {
      final pos = await getRescueLocation();
      if (!mounted) return;
      setState(() => _userPosition = pos);

      // Move the map camera to the user's real GPS location
      if (moveCamera) {
        _centeredOnce = true;
        _mapController.move(LatLng(pos.latitude, pos.longitude), 15);
      }
    } catch (_) {
      // If GPS is turned off, silently keep showing the fallback center
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  // Sends an HTTP GET request to Laravel (`GET /api/reports`) and parses the JSON
  Future<void> _fetchCases({bool silent = false}) async {
    // Safety check: remind developer if `--dart-define=PAW_API_URL=...` was forgotten
    if (baseUrl.isEmpty) {
      if (!silent && mounted) {
        setState(() => _error = 'PAW_API_URL is not configured.');
      }
      return;
    }

    if (!silent && mounted) {
      setState(() {
        _loadingCases = true;
        _error = null;
      });
    }

    try {
      // Builds `http://127.0.0.1:8000/api/reports` from `baseUrl`
      final uri = Uri.parse(baseUrl).resolve('/api/reports');
      final response = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw StateError('Server returned ${response.statusCode}');
      }

      // Laravel returns: {"success": true, "total": 3, "data": [ {...}, {...} ]}
      final decoded = jsonDecode(response.body);
      final rawList = decoded is Map ? decoded['data'] : decoded;
      final parsed = <RescueCase>[];

      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            final c = RescueCase.fromJson(item);
            if (c != null) parsed.add(c);
          } else if (item is Map) {
            final c = RescueCase.fromJson(Map<String, dynamic>.from(item));
            if (c != null) parsed.add(c);
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _cases =
            parsed; // Triggers UI rebuild so MarkerLayer draws the new pins
        _error = null;
      });
    } catch (e) {
      if (!silent && mounted) {
        setState(() => _error = 'Could not load cases: $e');
      }
    } finally {
      if (!silent && mounted) {
        setState(() => _loadingCases = false);
      }
    }
  }

  // Applies the user's chosen Category and Status filters in memory
  List<RescueCase> get _filteredCases {
    return _cases.where((c) {
      final matchesCategory =
          _selectedCategory == 'All' ||
          c.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesStatus =
          _selectedStatus == 'All' ||
          c.status.toLowerCase() == _selectedStatus.toLowerCase();
      return matchesCategory && matchesStatus;
    }).toList();
  }

  // Automatically moves/zooms the map camera to show all matching filtered pins
  void _focusFilteredCases() {
    final matching = _filteredCases;
    if (matching.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No rescue cases match this filter.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (matching.length == 1) {
      _mapController.move(matching.first.point, 16);
      return;
    }

    final bounds = LatLngBounds.fromPoints(
      matching.map((c) => c.point).toList(),
    );
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(48, 90, 48, 140),
        maxZoom: 16,
      ),
    );
  }

  // ============================================================================
  // 4. MARKER STYLING: Icon = Case Category, Color = Case Status (Rubric C3)
  // ============================================================================

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'injured':
      case 'injured stray':
        return Icons.healing;
      case 'abandoned':
      case 'abandoned pet':
        return Icons.pets;
      case 'trapped':
      case 'trapped animal':
        return Icons.lock_outline;
      case 'lost pet':
        return Icons.search;
      case 'suspected cruelty':
        return Icons.warning_amber_rounded;
      case 'wildlife':
      case 'wildlife in distress':
        return Icons.forest;
      default:
        return Icons.location_on;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return Colors.red.shade600; // Urgent / Newly reported
      case 'rescue in progress':
        return Colors.orange.shade700; // Rescuers on the way
      case 'rescued':
        return Colors.green.shade600; // Completed rescue
      default:
        return Colors.purple.shade600;
    }
  }

  // Ensures uploaded photo URLs from Laravel (`http://localhost:8000/storage/...`)
  // match the active `PAW_API_URL` host/port so images load properly on the phone.
  String _resolvePhotoUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    if (baseUrl.isEmpty) return rawUrl;
    final parsedPhoto = Uri.tryParse(rawUrl);
    final parsedBase = Uri.tryParse(baseUrl);
    if (parsedPhoto == null || parsedBase == null) return rawUrl;
    if (parsedPhoto.hasScheme) {
      return parsedPhoto
          .replace(
            scheme: parsedBase.scheme,
            host: parsedBase.host,
            port: parsedBase.hasPort ? parsedBase.port : null,
          )
          .toString();
    }
    return parsedBase.resolve(rawUrl).toString();
  }

  // ============================================================================
  // 5. INTERACTIVE POPUPS: Case Details Sheet & Filter Sheet
  // ============================================================================

  // Opens when a user taps any animal pin on the map
  void _showCaseDetails(RescueCase item) {
    final color = _statusColor(item.status);
    final imageUrl = _resolvePhotoUrl(item.photoUrl);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        foregroundColor: color,
                        child: Icon(_categoryIcon(item.category)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.animalType} • ${item.category}',
                              style: Theme.of(sheetContext)
                                  .textTheme
                                  .titleLarge,
                            ),
                            if (item.reportedAt != null)
                              Text(
                                'Reported: ${item.reportedAt}',
                                style: Theme.of(sheetContext)
                                    .textTheme
                                    .bodySmall,
                              ),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(
                          item.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: color,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Reported By: ${item.reportedBy ?? item.username ?? 'Anonymous'}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Location: ${item.latitude.toStringAsFixed(6)}, '
                    '${item.longitude.toStringAsFixed(6)}',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.description.isEmpty
                        ? 'No additional description provided.'
                        : item.description,
                  ),
                  if (imageUrl.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        imageUrl,
                        height: 190,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Opens when the user taps the "Filter" button at the bottom
  Future<void> _openFilterDialog() async {
    String tempCategory = _selectedCategory;
    String tempStatus = _selectedStatus;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter Rescue Cases',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: tempCategory,
                      decoration: const InputDecoration(
                        labelText: 'Case Category',
                        border: OutlineInputBorder(),
                      ),
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => tempCategory = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: tempStatus,
                      decoration: const InputDecoration(
                        labelText: 'Case Status',
                        border: OutlineInputBorder(),
                      ),
                      items: _statuses
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => tempStatus = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedCategory = 'All';
                              _selectedStatus = 'All';
                            });
                            Navigator.pop(sheetContext);
                            _focusFilteredCases();
                          },
                          child: const Text('Reset'),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () {
                            setState(() {
                              _selectedCategory = tempCategory;
                              _selectedStatus = tempStatus;
                            });
                            Navigator.pop(sheetContext);
                            _focusFilteredCases();
                          },
                          child: const Text('Apply Filter'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================================
  // 6. BUILD MAP LAYERS & UI OVERLAYS
  // ============================================================================

  // Converts GPS position + filtered RescueCase list into flutter_map Marker widgets
  List<Marker> _buildMarkers() {
    final markers = <Marker>[];

    // Layer A: Live User GPS Location Marker (Blue Dot with translucent halo)
    if (_userPosition != null) {
      markers.add(
        Marker(
          point: LatLng(_userPosition!.latitude, _userPosition!.longitude),
          width: 34,
          height: 34,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.blue.shade600,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
              ),
            ),
          ),
        ),
      );
    }

    // Layer B: Animal Case Markers (Circle color = Status, Icon inside = Category)
    for (final item in _filteredCases) {
      final color = _statusColor(item.status);
      markers.add(
        Marker(
          point: item.point,
          width: 44,
          height: 44,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: widget.previewOnly ? null : () => _showCaseDetails(item),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                _categoryIcon(item.category),
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  // Collapsible legend card explaining pin colors & icons
  Widget _buildLegendCard() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Map Legend',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => setState(() => _showLegend = !_showLegend),
                  child: Icon(
                    _showLegend ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                  ),
                ),
              ],
            ),
            if (_showLegend) ...[
              const SizedBox(height: 6),
              _legendRow(
                Icon(Icons.circle, size: 12, color: Colors.blue.shade600),
                'Your Location',
              ),
              _legendRow(
                Icon(Icons.circle, size: 12, color: Colors.red.shade600),
                'New Case',
              ),
              _legendRow(
                Icon(Icons.circle, size: 12, color: Colors.orange.shade700),
                'Rescue in Progress',
              ),
              _legendRow(
                Icon(Icons.circle, size: 12, color: Colors.green.shade600),
                'Rescued',
              ),
              const Divider(height: 10),
              _legendRow(const Icon(Icons.healing, size: 14), 'Injured'),
              _legendRow(const Icon(Icons.pets, size: 14), 'Abandoned'),
              _legendRow(const Icon(Icons.lock_outline, size: 14), 'Trapped'),
              _legendRow(const Icon(Icons.search, size: 14), 'Lost Pet'),
              _legendRow(
                const Icon(Icons.warning_amber_rounded, size: 14),
                'Cruelty',
              ),
              _legendRow(const Icon(Icons.forest, size: 14), 'Wildlife'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _legendRow(Widget leading, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Center on user GPS if available, otherwise center on the first case or UiTM Jasin
    final initialCenter = _userPosition != null
        ? LatLng(_userPosition!.latitude, _userPosition!.longitude)
        : (_cases.isNotEmpty ? _cases.first.point : _defaultCenter);

    // Core OpenStreetMap widget (from Lab 12.2)
    final map = FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: 15,
        interactionOptions: InteractionOptions(
          // Disable dragging/zooming when embedded as a static preview card on HomeScreen
          flags: widget.previewOnly
              ? InteractiveFlag.none
              : InteractiveFlag.all,
        ),
      ),
      children: [
        // 1. OpenStreetMap raster map tiles
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.paw_rescue_project',
        ),
        // 2. GPS blue dot + Animal case markers
        MarkerLayer(markers: _buildMarkers()),
        // 3. Required OpenStreetMap copyright attribution
        const RichAttributionWidget(
          attributions: [TextSourceAttribution('OpenStreetMap contributors')],
        ),
      ],
    );

    // Return just the rounded map when rendered inside HomeScreen's preview box
    if (widget.previewOnly) {
      return ClipRRect(borderRadius: BorderRadius.circular(12), child: map);
    }

    final hasActiveFilter =
        _selectedCategory != 'All' || _selectedStatus != 'All';

    // Full-screen Rescue Map UI: Stack overlays controls on top of the map
    return Stack(
      children: [
        map,
        // Top overlay: Error banner or active filter chip
        Positioned(
          top: 12,
          left: 12,
          right: 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null)
                Material(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              if (hasActiveFilter)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      label: Text(
                        'Filter: $_selectedCategory • $_selectedStatus '
                        '(${_filteredCases.length})',
                      ),
                      onDeleted: () {
                        setState(() {
                          _selectedCategory = 'All';
                          _selectedStatus = 'All';
                        });
                        _focusFilteredCases();
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Bottom-left overlay: Collapsible Map Legend
        Positioned(left: 12, bottom: 76, child: _buildLegendCard()),
        // Bottom-right overlay: Recenter on My GPS Location button
        Positioned(
          right: 12,
          bottom: 76,
          child: FloatingActionButton.small(
            heroTag: 'recenter_gps',
            tooltip: 'Center on my GPS location',
            onPressed: _locating
                ? null
                : () {
                    if (_userPosition != null) {
                      _mapController.move(
                        LatLng(
                          _userPosition!.latitude,
                          _userPosition!.longitude,
                        ),
                        16,
                      );
                    } else {
                      _fetchLocation(moveCamera: true);
                    }
                  },
            child: _locating
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
          ),
        ),
        // Bottom bar: Filter & Refresh buttons
        Positioned(
          left: 12,
          right: 12,
          bottom: 14,
          child: Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _openFilterDialog,
                  icon: const Icon(Icons.filter_list),
                  label: Text(
                    hasActiveFilter
                        ? 'Filter (${_filteredCases.length})'
                        : 'Filter',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _loadingCases ? null : () => _refreshAll(),
                  icon: _loadingCases
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}