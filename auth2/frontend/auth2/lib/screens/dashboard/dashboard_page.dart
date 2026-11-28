import 'package:flutter/material.dart';

import '../../auth/google_auth/google_auth_model.dart';
import '../../auth/auth_manager.dart';

class DashboardPage extends StatelessWidget {
  final GoogleAuthModel user;

  const DashboardPage({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auth2 Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthManager().signOut();

              if (!context.mounted) return;

              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (user.photoUrl != null)
              CircleAvatar(
                radius: 45,
                backgroundImage: NetworkImage(user.photoUrl!),
              ),

            const SizedBox(height: 20),

            Text(
              'Welcome ${user.name}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              user.email,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            const Text('You are successfully logged in!'),
          ],
        ),
      ),
    );
  }
}