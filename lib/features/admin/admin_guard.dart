import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';

class AdminGuard extends StatelessWidget {
  final Widget child;

  const AdminGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkAdminAccess(),
      builder: (context, snapshot) {

        // ── Still checking ─────────────────────────────
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF1A73E8),
              ),
            ),
          );
        }

        // ── Is admin — show screen ──────────────────────
        if (snapshot.data == true) {
          return child;
        }

        // ── Not admin — redirect to home ────────────────
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Access denied. Admins only.'),
              backgroundColor: Colors.red,
            ),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.home,
                (route) => false,
          );
        });

        // ── Show blank while redirecting ────────────────
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              color: Color(0xFF1A73E8),
            ),
          ),
        );
      },
    );
  }

  // ── Check if current user is admin ────────────────────
  Future<bool> _checkAdminAccess() async {
    try {
      // ── Not logged in ──────────────────────────────
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      // ── Check role in Firestore ────────────────────
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) return false;

      final role = doc.data()?['role'] ?? 'user';
      return role == 'admin';

    } catch (e) {
      return false;
    }
  }
}