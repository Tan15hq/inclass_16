import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:proj/main.dart';
final _mutedText = Color(0xFF5B5B5B);

class HomeScreen extends StatelessWidget {
  final User user;
  const HomeScreen({super.key, required this.user});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Colors.transparent,
        foregroundColor: _mutedText,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
            await FirebaseAuth.instance.signOut();
            // navigate back to the AuthHome and clear back stack
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const AuthHome()),
              (route) => false,
            );
          },
            icon: const Icon(Icons.logout),
            color: _mutedText,
          )
        ],
      ),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check_circle_outline, size: 72, color: Colors.green),
          const SizedBox(height: 12),
          Text('Welcome, ${user.email ?? "user"}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('UID: ${user.uid}', style: const TextStyle(color: Colors.black54)),
        ]),
      ),
    );
  }
}
