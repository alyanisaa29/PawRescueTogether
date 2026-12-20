import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'about.dart';
import 'config.dart';
import 'theme.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.onLogout,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;

  bool isLoading = true;
  bool isLoggingOut = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // Retrieve profile information
  Future<void> loadProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final preferences = await SharedPreferences.getInstance();
      final token = preferences.getString('token');

      if (token == null || token.isEmpty) {
        await clearSession();
        return;
      }

      final response = await http.get(
        Uri.parse(baseUrl).resolve('/api/profile'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 401) {
        await clearSession();
        return;
      }

      final result = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 &&
          result['success'] == true) {
        setState(() {
          profile = Map<String, dynamic>.from(
            result['data'],
          );
        });
      } else {
        setState(() {
          errorMessage = 'Unable to retrieve profile.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to connect to the server.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Remove locally stored login information
  Future<void> clearSession() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove('token');
    await preferences.remove('name');
    await preferences.remove('username');

    if (!mounted) return;

    widget.onLogout();
  }

  // Log out from the server
  Future<void> logout() async {
    setState(() {
      isLoggingOut = true;
      errorMessage = null;
    });

    try {
      final preferences = await SharedPreferences.getInstance();
      final token = preferences.getString('token');

      if (token == null || token.isEmpty) {
        await clearSession();
        return;
      }

      final response = await http.post(
        Uri.parse(baseUrl).resolve('/api/logout'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200 ||
          response.statusCode == 401) {
        await clearSession();
      } else {
        if (!mounted) return;

        setState(() {
          errorMessage = 'Logout failed. Please try again.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to connect. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoggingOut = false;
        });
      }
    }
  }

  // Reusable card for report statistics
  Widget statisticCard(
    String label,
    int value,
    IconData icon,
  ) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                icon,
                size: 30,
                color: PawTheme.violet,
              ),
              const SizedBox(height: 8),
              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: PawTheme.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Loading indicator
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Connection error
    if (profile == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              errorMessage ?? 'Profile unavailable.',
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: loadProfile,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadProfile,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile avatar
          const CircleAvatar(
            radius: 45,
            backgroundColor: PawTheme.yellow,
            child: Icon(
              Icons.person,
              size: 50,
              color: PawTheme.violet,
            ),
          ),

          const SizedBox(height: 16),

          // User's real name
          Text(
            profile!['name'],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: PawTheme.ink,
            ),
          ),

          const SizedBox(height: 4),

          // Username
          Text(
            '@${profile!['username']}',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 28),

          // Report statistics
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              statisticCard(
                'Total Reports',
                profile!['total_reports'] as int,
                Icons.assignment,
              ),
              const SizedBox(width: 8),
              statisticCard(
                'Animals Rescued',
                profile!['animals_rescued'] as int,
                Icons.pets,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Error message
          if (errorMessage != null) ...[
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 12),
          ],

          // About page button
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutScreen(),
                ),
              );
            },
            icon: const Icon(Icons.info_outline),
            label: const Text('About Paw Rescue'),
          ),

          const SizedBox(height: 12),

          // Logout button
          FilledButton.icon(
            onPressed: isLoggingOut ? null : logout,
            icon: const Icon(Icons.logout),
            label: Text(
              isLoggingOut ? 'Logging out...' : 'Logout',
            ),
          ),
        ],
      ),
    );
  }
}