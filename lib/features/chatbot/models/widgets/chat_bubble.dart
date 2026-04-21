import 'package:flutter/material.dart';
import '../chat_message.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == MessageSender.user;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // ── Bot avatar ─────────────────────────────
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF1A73E8),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF1A73E8).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.currency_exchange,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],

          // ── Message bubble ─────────────────────────
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isUser
                    ? const Color(0xFF1A73E8)
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: isUser
                    ? null
                    : Border.all(
                        color: const Color(0xFF1A73E8).withOpacity(0.3),
                        width: 1,
                      ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Message text or Loading ──────────────
                  message.isLoading
                      ? _buildLoadingDots()
                      : SelectableText(
                          message.text,
                          style: TextStyle(
                            color: isUser ? Colors.white : null,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),

                  // ── Action button if route exists ─────────
                  if (message.actionRoute != null &&
                      message.actionLabel != null) ...[
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(
                        context,
                        message.actionRoute!,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isUser
                              ? Colors.white.withOpacity(0.2)
                              : const Color(0xFF1A73E8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isUser
                                ? Colors.white.withOpacity(0.4)
                                : const Color(0xFF1A73E8).withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 12,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              message.actionLabel!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── User avatar ────────────────────────────
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF1A73E8).withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF1A73E8).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.person,
                color: Color(0xFF1A73E8),
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Animated loading dots ─────────────────────────────
  Widget _buildLoadingDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(0),
        const SizedBox(width: 4),
        _dot(150),
        const SizedBox(width: 4),
        _dot(300),
      ],
    );
  }

  Widget _dot(int delayMs) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + delayMs),
      builder: (context, value, _) {
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.4 + value * 0.6),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}
