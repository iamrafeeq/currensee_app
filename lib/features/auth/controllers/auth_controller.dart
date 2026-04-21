import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthController {
  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── SIGN UP ──────────────────────────────────────────
  Future<String?> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String country,
    required String password,
  }) async {
    try {
      // 1. Create user in Firebase Auth
      UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await userCredential.user!.updateDisplayName(fullName.trim());
      // 2. Save extra data in Firestore with timeout
      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
        'uid': userCredential.user!.uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': 'user',
        'phone': phone.trim(),
        'country': country.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Firestore timeout. Check your rules.');
        },
      );

      return null; // null means success

    } on FirebaseAuthException catch (e) {
      print('Auth error: ${e.code} — ${e.message}');
      if (e.code == 'email-already-in-use') {
        return 'This email is already registered.';
      } else if (e.code == 'weak-password') {
        return 'Password is too weak.';
      } else if (e.code == 'invalid-email') {
        return 'Invalid email address.';
      }
      return 'Signup failed. Please try again.';
    } catch (e) {
      if (kDebugMode) {
        print('General error: $e');
      }
      return 'Something went wrong: $e';
    }
  }

  // ── LOGIN
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return null; // null means success

    } on FirebaseAuthException catch (e) {
      print('Login error: ${e.code} — ${e.message}');
      if (e.code == 'user-not-found') {
        return 'No account found with this email.';
      } else if (e.code == 'wrong-password') {
        return 'Incorrect password.';
      } else if (e.code == 'invalid-email') {
        return 'Invalid email address.';
      } else if (e.code == 'invalid-credential') {
        return 'Invalid email or password.';
      }
      return 'Login failed. Please try again.';
    } catch (e) {
      if (kDebugMode) {
        print('General error: $e');
      }
      return 'Something went wrong. Please try again.';
    }
  }

  // ── LOGOUT ───────────────────────────────────────────
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ── GET CURRENT USER ─────────────────────────────────
  User? get currentUser => _auth.currentUser;



  Future<String?> deleteAccount() async {
    try {
      final user = _auth.currentUser!;
      final uid = user.uid;

      // 1. Delete Firestore data first
      await _firestore.collection('users').doc(uid).delete();

      // 2. Delete Auth account
      await user.delete();

      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return 'Please logout and login again before deleting.';
      }
      return 'Failed to delete account.';
    } catch (e) {
      return 'Something went wrong.';
    }
  }


}