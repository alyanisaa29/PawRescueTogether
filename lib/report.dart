import 'dart:async';
import 'dart:convert';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

//for map
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'config.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.active});

  final bool active;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final description = TextEditingController();

  String? animal;
  String? category;
  String? photoName;
  String? error;
  Uint8List? photo;
  Position? location;

  DateTime reportedAt = DateTime.now();
  bool locating = false;
  bool picking = false;
  bool sending = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) refreshLocation();
  }

  @override
  void didUpdateWidget(ReportScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && !sending && !locating) {
      refreshLocation();
    }
  }

  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  Future<void> refreshLocation() async {
    setState(() {
      locating = true;
      location = null;
      reportedAt = DateTime.now();
      error = null;
    });

    try {
      final result = await getRescueLocation();
      if (mounted) setState(() => location = result);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  Future<void> choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (!mounted || source == null) return;
    setState(() {
      picking = true;
      error = null;
    });

    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 85,
      );
      if (file == null) return;

      if (await file.length() > 5 * 1024 * 1024) {
        throw const FormatException('Choose a photo of 5 MB or smaller.');
      }

      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        photo = bytes;
        photoName = file.name;
      });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  String serverError(http.Response response) {
    if (response.statusCode == 401) return 'Please sign in again.';

    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        final errors = body['errors'];
        if (errors is Map) {
          final messages = errors.values.whereType<List>().expand((v) => v);
          if (messages.isNotEmpty) return messages.join('\n');
        }
        if (body['message'] is String) return body['message'] as String;
      }
    } on FormatException {
      // A server or proxy can return a plain-text error.
    }
    return 'The server could not save the report (${response.statusCode}).';
  }

  Future<void> submitReport() async {
    final position = location;
    final image = photo;

    if (animal == null ||
        category == null ||
        image == null ||
        position == null) {
      setState(() {
        error =
            'Choose an animal and category, add a photo, '
            'and wait for your location.';
      });
      return;
    }

    if (baseUrl.isEmpty) {
      setState(
        () => error = 'The Laravel server address has not been set yet.',
      );
      return;
    }

    setState(() {
      sending = true;
      error = null;
    });

    final client = http.Client();

    try {
      final preferences = await SharedPreferences.getInstance();
      final token = preferences.getString('token');
      if (token == null || token.isEmpty) {
        throw StateError('Please sign in before submitting a report.');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(baseUrl).resolve('/api/reports'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final device = await DeviceInfoPlugin().androidInfo;
        request.headers['User-Agent'] =
            'PawRescue/1.0 (Android ${device.version.release}; '
            '${device.manufacturer} ${device.model})';
      }

      request.fields.addAll({
        'animal_type': animal!,
        'category': category!,
        'description': description.text.trim(),
        'latitude': position.latitude.toString(),
        'longitude': position.longitude.toString(),
        'reported_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(reportedAt),
      });

      request.files.add(
        http.MultipartFile.fromBytes('photo', image, filename: photoName),
      );

      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 45));

      if (!mounted) return;

      if (response.statusCode != 201) {
        setState(() => error = serverError(response));
        return;
      }

      setState(() {
        animal = null;
        category = null;
        photo = null;
        photoName = null;
        description.clear();
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Report submitted')));
      await refreshLocation();
    } on TimeoutException {
      if (mounted) {
        setState(() {
          error =
              'The server took too long. Check whether the report arrived '
              'before submitting it again.';
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      client.close();
      if (mounted) setState(() => sending = false);
    }
  }

  Widget choices(
    String title,
    List<String> options,
    String? selected,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        RadioGroup<String>(
          groupValue: selected,
          onChanged: onChanged,
          child: Column(
            children: [
              for (final option in options)
                RadioListTile<String>(
                  value: option,
                  title: Text(option),
                  enabled: !sending,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final position = location;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        choices(
          'Animal type',
          const ['Dog', 'Cat', 'Bird', 'Wildlife', 'Other'],
          animal,
          (value) => setState(() => animal = value),
        ),
        choices(
          'Case category',
          const [
            'Injured',
            'Abandoned',
            'Trapped',
            'Lost Pet',
            'Suspected Cruelty',
          ],
          category,
          (value) => setState(() => category = value),
        ),
        TextField(
          controller: description,
          enabled: !sending,
          maxLines: 3,
          maxLength: 2000,
          decoration: const InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(),
          ),
        ),
        OutlinedButton.icon(
          onPressed: sending || picking ? null : choosePhoto,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Choose image'),
        ),
        if (photo != null)
          Image.memory(photo!, height: 170, fit: BoxFit.contain),
        const SizedBox(height: 16),
        Text(
          'Date and time: ${DateFormat('dd/MM/yyyy HH:mm').format(reportedAt)}',
        ),
        if (locating)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Text('Finding your location…'),
              ],
            ),
          )
        else if (position == null)
          const Text('Location unavailable')
        else ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(position.latitude, position.longitude),
                  initialZoom: 16,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.paw_rescue_project',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(position.latitude, position.longitude),
                        width: 40,
                        height: 40,
                        alignment: Alignment.topCenter,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Latitude: ${position.latitude.toStringAsFixed(6)}\n'
            'Longitude: ${position.longitude.toStringAsFixed(6)}',
          ),
        ],
        TextButton(
          onPressed: locating || sending ? null : refreshLocation,
          child: const Text('Refresh time and location'),
        ),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        FilledButton(
          onPressed: sending || locating || picking ? null : submitReport,
          child: sending
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Submit report'),
        ),
      ],
    );
  }
}
