import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  // Open the GitHub repository
  Future<void> openGitHub(BuildContext context) async {
    final url = Uri.parse(
      'https://github.com/alyanisaa29/PawRescueTogether',
    );

    try {
      final opened = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        throw Exception('Unable to open link');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open GitHub repository.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Paw Rescue'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Application logo
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/images/iconlogo.png',
                  height: 110,
                  width: 110,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Application name
            const Text(
              'Paw Rescue Together',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Version 1.0.0',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Application information card
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'About the Application',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 12),

                    Text(
                      'Paw Rescue Together is a mobile application '
                      'designed to support animal rescue efforts. '
                      'Users can report animals in need, view rescue '
                      'cases on an interactive map and monitor '
                      'rescue progress.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Developer information
            const Text(
              'Meet Our Developers',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // Developer 1 - Nisa
            const DeveloperCard(
              image: 'assets/images/developers/nisa.png',
              name: 'Khayrien Nuur Alyanisaa Binti Khairul Yazid',
              studentId: '2024269102',
              role: 'Project Leader & Mobile Application Developer',
              responsibility:
                  'Application Structure, User Interface Design, '
                  'Animal Report Submission and Video Presentation.',
            ),

            // Developer 2 - Nuha
            const DeveloperCard(
              image: 'assets/images/developers/nuha.png',
              name: 'Nuha Zafirah Binti Azmi',
              studentId: '2024237022',
              role: 'Backend & Web Application Developer',
              responsibility:
                  'Database Management, Server-Side Development '
                  'and Web-Based Administration.',
            ),

            // Developer 3 - Aisyah
            const DeveloperCard(
              image: 'assets/images/developers/aisyah.png',
              name: 'Nur Aisyah Binti Suhaimi',
              studentId: '2024211216',
              role: 'Mobile Application Developer',
              responsibility:
                  'Interactive Rescue Map, GPS Location Services, '
                  'Map Markers and Case Filtering.',
            ),

            // Developer 4 - Syairah
            const DeveloperCard(
              image: 'assets/images/developers/syai.jpg',
              name: 'Nur Syairah Binti Mohmad Azman',
              studentId: '2024271888',
              role: 'Mobile Application Developer',
              responsibility:
                  'User Authentication, Session Management, '
                  'User Profile, Animal Case Details, '
                  'About Page and GitHub Documentation.',
            ),

            const SizedBox(height: 16),

            // Project repository card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Project Repository',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Clickable GitHub button
                    FilledButton.icon(
                      onPressed: () => openGitHub(context),
                      icon: const Icon(Icons.code),
                      label: const Text('View GitHub Repository'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Copyright information
            const Text(
              '© 2026 Paw Rescue Together',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'ICT602 – Mobile Technology\n'
              'Universiti Teknologi MARA (UiTM)\n'
              'All Rights Reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(
                height: 1.5,
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// Reusable card for developer information
class DeveloperCard extends StatelessWidget {
  final String image;
  final String name;
  final String studentId;
  final String role;
  final String responsibility;

  const DeveloperCard({
    super.key,
    required this.image,
    required this.name,
    required this.studentId,
    required this.role,
    required this.responsibility,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Developer photograph
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                image,
                width: 85,
                height: 115,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(width: 14),

            // Developer details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(studentId),

                  const SizedBox(height: 8),

                  Text(
                    role,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    responsibility,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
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
}