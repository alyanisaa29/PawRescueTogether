import 'package:flutter/material.dart';

class CaseDetailsScreen extends StatelessWidget {
  final int caseId;
  final String animalType;
  final String category;
  final String description;
  final String status;
  final String reportedBy;
  final String reportedAt;
  final double latitude;
  final double longitude;
  final String photoUrl;

  const CaseDetailsScreen({
    super.key,
    required this.caseId,
    required this.animalType,
    required this.category,
    required this.description,
    required this.status,
    required this.reportedBy,
    required this.reportedAt,
    required this.latitude,
    required this.longitude,
    required this.photoUrl,
  });

  // Display colour according to rescue status
  Color get statusColor {
    switch (status) {
      case 'Rescued':
        return Colors.green;
      case 'Rescue in Progress':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  // Reusable information row
  Widget informationRow(
    IconData icon,
    String label,
    String value,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }

  // Displayed when a photograph is unavailable
  Widget photoPlaceholder(String message) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.image_not_supported_outlined,
              size: 48,
            ),
            const SizedBox(height: 8),
            Text(message),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Case Details'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Case photograph
            Card(
              clipBehavior: Clip.antiAlias,
              child: photoUrl.isEmpty
                  ? photoPlaceholder('No photograph available')
                  : Image.network(
                      photoUrl,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return photoPlaceholder(
                          'Unable to load photograph',
                        );
                      },
                    ),
            ),

            const SizedBox(height: 16),

            // Animal type
            Text(
              animalType,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Case #$caseId',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Rescue status
            Center(
              child: Chip(
                avatar: const Icon(
                  Icons.pets,
                  color: Colors.white,
                ),
                label: Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: statusColor,
                side: BorderSide.none,
              ),
            ),

            const SizedBox(height: 16),

            // Case information
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Case Information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    informationRow(
                      Icons.pets,
                      'Animal Type',
                      animalType,
                    ),

                    const Divider(),

                    informationRow(
                      Icons.category_outlined,
                      'Case Category',
                      category,
                    ),

                    const Divider(),

                    informationRow(
                      Icons.person_outline,
                      'Reported By',
                      reportedBy,
                    ),

                    const Divider(),

                    informationRow(
                      Icons.calendar_today_outlined,
                      'Reported Date and Time',
                      reportedAt,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Case description
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      description.isEmpty
                          ? 'No description provided.'
                          : description,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // GPS coordinates
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Case Location',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    informationRow(
                      Icons.location_on_outlined,
                      'Latitude',
                      latitude.toStringAsFixed(6),
                    ),

                    const Divider(),

                    informationRow(
                      Icons.location_on_outlined,
                      'Longitude',
                      longitude.toStringAsFixed(6),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Back to Rescue Map'),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}