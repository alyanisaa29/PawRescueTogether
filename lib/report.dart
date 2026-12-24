import 'dart:async';
import 'dart:convert';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'config.dart';
import 'theme.dart';

// ============================================================
// REPORT SCREEN
// ============================================================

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
  String? locationError;

  Uint8List? photo;
  Position? location;

  DateTime reportedAt = DateTime.now();

  bool locating = false;
  bool picking = false;
  bool sending = false;

  // ============================================================
  // INITIALISATION
  // ============================================================

  @override
  void initState() {
    super.initState();

    if (widget.active) {
      refreshLocation();
    }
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

  // ============================================================
  // AUTOMATIC GPS, DATE AND TIME
  // ============================================================

  Future<void> refreshLocation() async {
    if (locating) return;

    setState(() {
      locating = true;
      location = null;
      reportedAt = DateTime.now();
      locationError = null;
      error = null;
    });

    try {
      final result = await getRescueLocation();

      if (!mounted) return;

      setState(() {
        location = result;
      });
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        locationError = 'Location detection timed out. Please refresh.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        locationError = e.toString().replaceFirst('Bad state: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          locating = false;
        });
      }
    }
  }

  // ============================================================
  // CAMERA AND GALLERY
  // ============================================================

  Future<void> choosePhoto() async {
    if (sending || picking) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,

      backgroundColor: Colors.white,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),

      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Container(
                  width: 45,
                  height: 5,

                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Add Photo Evidence',

                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: PawTheme.ink,
                  ),
                ),

                const SizedBox(height: 18),

                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),

                    decoration: BoxDecoration(
                      color: PawTheme.violet.withValues(alpha: 0.12),

                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: PawTheme.violet,
                    ),
                  ),

                  title: const Text(
                    'Camera',

                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),

                  subtitle: const Text('Take a new photo'),

                  trailing: const Icon(Icons.chevron_right_rounded),

                  onTap: () {
                    Navigator.pop(sheetContext, ImageSource.camera);
                  },
                ),

                const Divider(),

                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),

                    decoration: BoxDecoration(
                      color: PawTheme.mint.withValues(alpha: 0.4),

                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: const Icon(
                      Icons.photo_library_rounded,
                      color: PawTheme.ink,
                    ),
                  ),

                  title: const Text(
                    'Gallery',

                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),

                  subtitle: const Text('Choose an existing photo'),

                  trailing: const Icon(Icons.chevron_right_rounded),

                  onTap: () {
                    Navigator.pop(sheetContext, ImageSource.gallery);
                  },
                ),

                const SizedBox(height: 10),

                TextButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                  },

                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        );
      },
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
        throw const FormatException(
          'Please choose a photo of 5 MB or smaller.',
        );
      }

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        photo = bytes;
        photoName = file.name;
      });
    } on FormatException catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.message;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = 'Unable to select the photo. Please check your permissions and try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          picking = false;
        });
      }
    }
  }

  // ============================================================
  // REMOVE PHOTO
  // ============================================================

  void removePhoto() {
    setState(() {
      photo = null;
      photoName = null;
      error = null;
    });
  }

  // ============================================================
  // SERVER ERROR HANDLING
  // ============================================================

  String serverError(http.Response response) {
    if (response.statusCode == 401) {
      return 'Your session has expired. Please sign in again.';
    }

    if (response.statusCode == 413) {
      return 'The uploaded photo is too large.';
    }

    if (response.statusCode >= 500) {
      return 'The server is unavailable. Please try again later.';
    }

    try {
      final body = jsonDecode(response.body);

      if (body is Map) {
        final errors = body['errors'];

        if (errors is Map) {
          final messages = errors.values.whereType<List>().expand(
            (value) => value,
          );

          if (messages.isNotEmpty) {
            return messages.join('\n');
          }
        }

        if (body['message'] is String) {
          return body['message'] as String;
        }
      }
    } on FormatException {
      // The server may return a non-JSON response.
    }

    return 'Unable to submit the report (${response.statusCode}).';
  }

  // ============================================================
  // FORM VALIDATION
  // ============================================================

  bool validateReport() {
    String? message;

    if (animal == null) {
      message = 'Please select an animal type.';
    } else if (category == null) {
      message = 'Please select a case category.';
    } else if (description.text.trim().isEmpty) {
      message = 'Please enter a description of the animal case.';
    } else if (photo == null) {
      message = 'Please upload a photo as supporting evidence.';
    } else if (location == null) {
      message = 'Please enable your GPS and refresh your location.';
    } else if (baseUrl.isEmpty) {
      message = 'The Laravel server address has not been configured.';
    }

    setState(() {
      error = message;
    });

    return message == null;
  }

  // ============================================================
  // SUBMIT REPORT TO LARAVEL
  // ============================================================

  Future<void> submitReport() async {
    if (sending || locating || picking) return;

    FocusScope.of(context).unfocus();

    if (!validateReport()) return;

    final position = location!;
    final image = photo!;

    setState(() {
      sending = true;
      error = null;
    });

    final client = http.Client();

    try {
      // Retrieve Member 2's authentication token.

      final preferences = await SharedPreferences.getInstance();

      final token = preferences.getString('token');

      if (token == null || token.isEmpty) {
        throw StateError('Please sign in before submitting a report.');
      }

      // Create Laravel multipart request.

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(baseUrl).resolve('/api/reports'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Collect Android device information.

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final device = await DeviceInfoPlugin().androidInfo;

        request.headers['User-Agent'] =
            'PawRescue/1.0 '
            '(Android ${device.version.release}; '
            '${device.manufacturer} ${device.model})';
      }

      // Report information.

      request.fields.addAll({
        'animal_type': animal!,
        'category': category!,
        'description': description.text.trim(),
        'latitude': position.latitude.toString(),
        'longitude': position.longitude.toString(),
        'reported_at': DateFormat('yyyy-MM-dd HH:mm:ss').format(reportedAt),
      });

      // Attach photo evidence.

      request.files.add(
        http.MultipartFile.fromBytes(
          'photo',
          image,
          filename: photoName ?? 'animal_report.jpg',
        ),
      );

      // Send request.

      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 45));

      if (!mounted) return;

      if (response.statusCode != 201) {
        setState(() {
          error = serverError(response);
        });

        return;
      }

      // Clear the form after successful submission.

      setState(() {
        animal = null;
        category = null;
        photo = null;
        photoName = null;
        description.clear();
        error = null;
      });

      // Success notification.

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF18744D),

          behavior: SnackBarBehavior.floating,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),

          duration: const Duration(seconds: 4),

          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),

              SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Report submitted successfully! '
                  'Thank you for helping.',
                ),
              ),
            ],
          ),
        ),
      );

      await refreshLocation();
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        error =
            'The server took too long. Check whether your report '
            'was received before submitting again.';
      });
    } on http.ClientException {
      if (!mounted) return;

      setState(() {
        error =
            'Unable to connect to the server. '
            'Please check your connection and try again.';
      });
    } on StateError catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.message;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error =
            'Something went wrong while submitting your report. '
            'Please try again.';
      });
    } finally {
      client.close();

      if (mounted) {
        setState(() {
          sending = false;
        });
      }
    }
  }

  // ============================================================
  // REUSABLE SECTION CARD
  // ============================================================

  Widget sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color: PawTheme.ink.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),

                decoration: BoxDecoration(
                  color: PawTheme.violet.withValues(alpha: 0.10),

                  borderRadius: BorderRadius.circular(13),
                ),

                child: Icon(icon, color: PawTheme.violet, size: 22),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,

                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: PawTheme.ink,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          child,
        ],
      ),
    );
  }

  // ============================================================
  // SELECTABLE ANIMAL AND CATEGORY CHIPS
  // ============================================================

  Widget choices(
    List<String> options,
    String? selected,
    ValueChanged<String> onChanged,
  ) {
    return Wrap(
      spacing: 9,
      runSpacing: 10,

      children: options.map((option) {
        final isSelected = selected == option;

        return ChoiceChip(
          label: Text(option),

          selected: isSelected,

          showCheckmark: true,

          checkmarkColor: Colors.white,

          selectedColor: PawTheme.violet,

          backgroundColor: const Color(0xFFF5F2FC),

          labelStyle: TextStyle(
            color: isSelected ? Colors.white : PawTheme.ink,

            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),

          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),

          side: BorderSide(
            color: isSelected ? PawTheme.violet : const Color(0xFFE8E1F7),
          ),

          onSelected: sending
              ? null
              : (_) {
                  onChanged(option);
                },
        );
      }).toList(),
    );
  }

  // ============================================================
  // AUTOMATIC INFORMATION ROW
  // ============================================================

  Widget informationRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: Row(
        children: [
          Icon(icon, size: 21, color: PawTheme.violet),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              label,

              style: const TextStyle(color: Color(0xFF74677D), fontSize: 13),
            ),
          ),

          Flexible(
            child: Text(
              value,

              textAlign: TextAlign.right,

              style: const TextStyle(
                color: PawTheme.ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PHOTO UPLOAD INTERFACE
  // ============================================================

  Widget photoSection() {
    return sectionCard(
      icon: Icons.camera_alt_rounded,

      title: 'Photo Evidence *',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Material(
            color: const Color(0xFFF5F2FC),

            borderRadius: BorderRadius.circular(18),

            child: InkWell(
              borderRadius: BorderRadius.circular(18),

              onTap: sending || picking ? null : choosePhoto,

              child: Container(
                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),

                  border: Border.all(
                    color: PawTheme.violet.withValues(alpha: 0.25),
                  ),
                ),

                child: picking
                    ? const SizedBox(
                        height: 150,

                        child: Center(child: CircularProgressIndicator()),
                      )
                    : photo != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),

                        child: Image.memory(
                          photo!,
                          height: 210,
                          width: double.infinity,
                          fit: BoxFit.contain,

                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox(
                              height: 150,

                              child: Center(
                                child: Text('Unable to preview this image.'),
                              ),
                            );
                          },
                        ),
                      )
                    : const Padding(
                        padding: EdgeInsets.symmetric(vertical: 25),

                        child: Column(
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 45,
                              color: PawTheme.violet,
                            ),

                            SizedBox(height: 12),

                            Text(
                              'Add a Photo',

                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: PawTheme.violet,
                              ),
                            ),

                            SizedBox(height: 6),

                            Text(
                              'Camera or Gallery',

                              style: TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'JPG, PNG or WebP • Maximum 5 MB',

            textAlign: TextAlign.center,

            style: TextStyle(fontSize: 12, color: Color(0xFF74677D)),
          ),

          if (photo != null) ...[
            const SizedBox(height: 12),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,

              children: [
                TextButton.icon(
                  onPressed: sending || picking ? null : choosePhoto,

                  icon: const Icon(Icons.change_circle_outlined),

                  label: const Text('Change photo'),
                ),

                TextButton.icon(
                  onPressed: sending || picking ? null : removePhoto,

                  icon: const Icon(Icons.delete_outline, color: Colors.red),

                  label: const Text(
                    'Remove',

                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // OPENSTREETMAP PREVIEW
  // ============================================================

  Widget locationMap(Position position) {
    return SizedBox(
      height: 200,

      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),

        child: FlutterMap(
          key: ValueKey('${position.latitude},${position.longitude}'),

          options: MapOptions(
            initialCenter: LatLng(position.latitude, position.longitude),

            initialZoom: 16,

            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),

          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

              userAgentPackageName: 'com.example.paw_rescue_project',
            ),

            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(position.latitude, position.longitude),

                  width: 45,
                  height: 45,

                  alignment: Alignment.topCenter,

                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 45,
                  ),
                ),
              ],
            ),

            ExpandableAttributionLayer(
              expandedBuilder: (context) {
                return GestureDetector(
                  onTap: () async {
                    await launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                    );
                  },

                  child: const Text(
                    '© OpenStreetMap contributors',

                    style: TextStyle(
                      fontSize: 10,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DATE, TIME AND LOCATION INTERFACE
  // ============================================================

  Widget reportInformation() {
    final position = location;

    return sectionCard(
      icon: Icons.location_on_rounded,

      title: 'Report Information',

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Container(
            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: PawTheme.mint.withValues(alpha: 0.3),

              borderRadius: BorderRadius.circular(14),
            ),

            child: const Row(
              children: [
                Icon(Icons.auto_awesome_rounded, size: 19, color: PawTheme.ink),

                SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Date, time and GPS are captured automatically.',

                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PawTheme.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          informationRow(
            Icons.calendar_month_rounded,
            'Date',
            DateFormat('dd MMM yyyy').format(reportedAt),
          ),

          informationRow(
            Icons.access_time_rounded,
            'Time',
            DateFormat('hh:mm a').format(reportedAt),
          ),

          if (locating)
            const Padding(
              padding: EdgeInsets.all(20),

              child: Column(
                children: [
                  CircularProgressIndicator(),

                  SizedBox(height: 12),

                  Text('Detecting your location...'),
                ],
              ),
            )
          else if (position == null)
            Container(
              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: const Color(0xFFFFE5E5),
                borderRadius: BorderRadius.circular(14),
              ),

              child: Text(
                locationError ?? 'Location unavailable. Please refresh.',

                style: const TextStyle(color: Color(0xFFB3261E)),
              ),
            )
          else ...[
            informationRow(
              Icons.my_location_rounded,
              'Latitude',
              position.latitude.toStringAsFixed(6),
            ),

            informationRow(
              Icons.explore_outlined,
              'Longitude',
              position.longitude.toStringAsFixed(6),
            ),

            const SizedBox(height: 6),

            locationMap(position),
          ],

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: locating || sending ? null : refreshLocation,

            icon: const Icon(Icons.refresh_rounded),

            label: const Text('Refresh Time & Location'),

            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MAIN REPORT INTERFACE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),

        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),

          children: [
            // ==================================================
            // HEADER BANNER
            // ==================================================

            Container(
              padding: const EdgeInsets.all(22),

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

              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          'Report an Animal',

                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          'Your report could help save a life.',

                          style: TextStyle(
                            color: PawTheme.cream,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: 12),

                  Icon(Icons.pets_rounded, size: 52, color: PawTheme.yellow),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // ==================================================
            // ANIMAL TYPE
            // ==================================================
            sectionCard(
              icon: Icons.pets_rounded,

              title: 'Animal Type *',

              child: choices(
                const ['Dog', 'Cat', 'Bird', 'Wildlife', 'Other'],

                animal,

                (value) {
                  setState(() {
                    animal = value;
                    error = null;
                  });
                },
              ),
            ),

            // ==================================================
            // CASE CATEGORY
            // ==================================================
            sectionCard(
              icon: Icons.category_rounded,

              title: 'Case Category *',

              child: choices(
                const [
                  'Injured',
                  'Abandoned',
                  'Trapped',
                  'Lost Pet',
                  'Suspected Cruelty',
                ],

                category,

                (value) {
                  setState(() {
                    category = value;
                    error = null;
                  });
                },
              ),
            ),

            // ==================================================
            // DESCRIPTION
            // ==================================================
            sectionCard(
              icon: Icons.description_outlined,

              title: 'Description *',

              child: TextField(
                controller: description,

                enabled: !sending,

                maxLines: 5,

                maxLength: 2000,

                textCapitalization: TextCapitalization.sentences,

                onChanged: (_) {
                  if (error != null) {
                    setState(() {
                      error = null;
                    });
                  }
                },

                decoration: InputDecoration(
                  hintText:
                      'Describe the animal’s condition, '
                      'appearance and surroundings...',

                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF83778C),
                  ),

                  filled: true,

                  fillColor: const Color(0xFFF8F6FC),

                  contentPadding: const EdgeInsets.all(16),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),

                    borderSide: const BorderSide(color: Color(0xFFE8E1F7)),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),

                    borderSide: const BorderSide(
                      color: PawTheme.violet,
                      width: 2,
                    ),
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            // ==================================================
            // PHOTO EVIDENCE
            // ==================================================
            photoSection(),

            // ==================================================
            // AUTOMATIC REPORT INFORMATION
            // ==================================================
            reportInformation(),

            // ==================================================
            // VALIDATION ERROR
            // ==================================================
            if (error != null) ...[
              Container(
                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: const Color(0xFFFFE5E5),
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Color(0xFFB3261E),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        error!,

                        style: const TextStyle(
                          color: Color(0xFFB3261E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ],

            // ==================================================
            // SUBMIT REPORT BUTTON
            // ==================================================
            FilledButton.icon(
              onPressed: sending || locating || picking ? null : submitReport,

              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 58),

                backgroundColor: PawTheme.violet,

                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),

              icon: sending
                  ? const SizedBox(
                      width: 22,
                      height: 22,

                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),

              label: Text(
                sending ? 'Submitting Report...' : 'Submit Report',

                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Please ensure all information is accurate '
              'before submitting.',

              textAlign: TextAlign.center,

              style: TextStyle(fontSize: 12, color: Color(0xFF74677D)),
            ),
          ],
        ),
      ),
    );
  }
}
