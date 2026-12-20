
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'login.dart';

class SessionGate extends StatefulWidget {
  final Widget Function(VoidCallback onLogout) homeBuilder;

  const SessionGate({
    super.key,
    required this.homeBuilder,
  });

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  bool isLoading = true;
  bool isLoggedIn = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    checkSession();
  }

  Future<void> checkSession() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final preferences =
          await SharedPreferences.getInstance();

      final token = preferences.getString('token');

      if (token == null || token.isEmpty) {
        isLoggedIn = false;
        return;
      }

      final response = await http.get(
        Uri.parse(baseUrl).resolve('/api/profile'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        isLoggedIn = true;
      } else if (response.statusCode == 401) {
        await preferences.remove('token');
        await preferences.remove('name');
        await preferences.remove('username');

        isLoggedIn = false;
      } else {
        errorMessage = 'Unable to verify your session.';
      }
    } catch (e) {
      errorMessage = 'Unable to connect to the server.';
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void handleLogin() {
    setState(() {
      isLoggedIn = true;
    });
  }

  void handleLogout() {
    setState(() {
      isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(errorMessage!),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: checkSession,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (isLoggedIn) {
      return widget.homeBuilder(handleLogout);
    }

    return LoginScreen(
      onLogin: handleLogin,
    );
  }
}
