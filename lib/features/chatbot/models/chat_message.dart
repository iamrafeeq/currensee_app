enum MessageSender { user, bot }

class ChatMessage {
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isLoading;
  final String? actionLabel;  // ← button label e.g. "Go to Login"
  final String? actionRoute;  // ← route e.g. "/login"

  ChatMessage({
    required this.text,
    required this.sender,
    required this.timestamp,
    this.isLoading = false,
    this.actionLabel,
    this.actionRoute,
  });
}