import 'package:flutter/material.dart';

class QuickReplies extends StatelessWidget {
  final Function(String) onTap;

  const QuickReplies({super.key, required this.onTap});

  // ── Quick suggestion chips ────────────────────────────
  final List<String> _suggestions = const [
    '💱 How to convert currency?',
    '🔔 How to set rate alert?',
    '📈 View historical rates',
    '🌍 Best currency for travel?',
    '📰 Latest currency news',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => onTap(_suggestions[index]),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF1A73E8).withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF1A73E8).withOpacity(0.4),
                  width: 1,
                ),
              ),
              child: Text(
                _suggestions[index],
                style: const TextStyle(
                  color: Color(0xFF1A73E8),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}