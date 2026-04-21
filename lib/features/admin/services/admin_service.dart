import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Check if user is admin
  Future<bool> isAdmin(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data()?['role'] == 'admin';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Get total users count
  Future<int> getTotalUsers() async {
    try {
      final snap = await _firestore.collection('users').get();
      return snap.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // ── Get total conversions count ───────────────────────
  Future<int> getTotalConversions() async {
    try {
      final snap = await _firestore.collection('conversions').get();
      return snap.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // ── Get total alerts count ────────────────────────────
  Future<int> getTotalAlerts() async {
    try {
      final snap = await _firestore.collection('alerts').get();
      return snap.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // ── Get total feedback count ──────────────────────────
  Future<int> getTotalFeedback() async {
    try {
      final snap = await _firestore.collection('feedback').get();
      return snap.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // ── Get today's conversions count ─────────────────────
  Future<int> getTodayConversions() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final snap = await _firestore
          .collection('conversions')
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .get();
      return snap.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // ── Get all users ─────────────────────────────────────
  Stream<QuerySnapshot> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ── Get all conversions ───────────────────────────────
  Stream<QuerySnapshot> getAllConversions() {
    return _firestore
        .collection('conversions')
        .orderBy('date', descending: true)
        .snapshots();
  }

  // ── Get all alerts ────────────────────────────────────
  Stream<QuerySnapshot> getAllAlerts() {
    return _firestore
        .collection('alerts')
        .snapshots();
  }

  // ── Get all feedback ──────────────────────────────────
  Stream<QuerySnapshot> getAllFeedback() {
    return _firestore
        .collection('feedback')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ── Get most popular currency pairs ───────────────────
  Future<Map<String, int>> getTopCurrencyPairs() async {
    try {
      final snap = await _firestore
          .collection('conversions')
          .limit(100)
          .get();

      final Map<String, int> pairs = {};
      for (final doc in snap.docs) {
        final data = doc.data();
        final pair = '${data['from']} → ${data['to']}';
        pairs[pair] = (pairs[pair] ?? 0) + 1;
      }

      // ── Sort by count descending ───────────────────
      final sorted = Map.fromEntries(
        pairs.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)),
      );

      // ── Return top 5 only ──────────────────────────
      return Map.fromEntries(sorted.entries.take(5));
    } catch (e) {
      return {};
    }
  }

  // ── Delete user ───────────────────────────────────────
  Future<void> deleteUser(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  // ── Delete conversion ─────────────────────────────────
  Future<void> deleteConversion(String docId) async {
    await _firestore.collection('conversions').doc(docId).delete();
  }

  // ── Delete alert ──────────────────────────────────────
  Future<void> deleteAlert(String docId) async {
    await _firestore.collection('alerts').doc(docId).delete();
  }

  // ── Delete feedback ───────────────────────────────────
  Future<void> deleteFeedback(String docId) async {
    await _firestore.collection('feedback').doc(docId).delete();
  }
}