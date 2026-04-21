import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../home/screens/home_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Firebase stream — automatically fires when auth state changes
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        // Still loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF1A73E8),
              ),
            ),
          );
        }

        // Always go to HomeScreen
        // HomeScreen itself handles what to show
        // based on whether user is logged in or not
        return const HomeScreen();
      },
    );
  }
}