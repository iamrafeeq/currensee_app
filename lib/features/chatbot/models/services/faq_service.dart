// ── FAQ Service ───────────────────────────────────────
// Checks Firestore FAQ collection for a matching answer
// before calling the AI API

import 'package:cloud_firestore/cloud_firestore.dart';

class FaqService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Check if user message matches any FAQ ─────────────
  Future<String?> getAnswer(String userMessage) async {
    try {
      final input = userMessage.toLowerCase().trim();

      // Get all FAQs from Firestore
      final snapshot = await _firestore.collection('faqs').get();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final keywords = List<String>.from(data['keywords'] ?? []);

        // Check if any keyword exists in user message
        final matched = keywords.any(
              (keyword) => input.contains(keyword.toLowerCase()),
        );

        if (matched) {
          return data['answer'] as String?; // ← return FAQ answer
        }
      }

      return null; // ← no match found, will call Groq

    } catch (e) {
      return null; // ← on error, fall through to Groq
    }
  }
}