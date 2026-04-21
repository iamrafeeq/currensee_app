import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../chat_message.dart';
// import '../models/chat_message.dart';
import '../services/faq_service.dart';
import '../services/groq_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input.dart';
import '../widgets/quick_replies.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FaqService _faqService = FaqService();
  final GroqService _groqService = GroqService();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _showQuickReplies = true;
// ── User data ─────────────────────────────────────────
  String _userName = '';
  String _userEmail = '';
  String _userCountry = '';
  String _defaultCurrency = '';
  List<Map<String, dynamic>> _recentHistory = [];
  bool _isLoggedIn = false;


  @override
  void initState() {
    super.initState();
    _loadUserData().then((_) {
      // ── Personalized greeting ──────────────────────
      final greeting = _isLoggedIn && _userName.isNotEmpty
          ? '👋 Hi $_userName! Welcome back to CurrenSee Assistant.\n\nI can see your account details and conversion history. Ask me anything about your account or currencies!'
          : '👋 Hi! I\'m your CurrenSee Assistant.\n\nI can help you with currency conversions, exchange rates, and how to use the app. What would you like to know?';

      _addBotMessage(greeting);
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ── Add bot message ───────────────────────────────────
  void _addBotMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        sender: MessageSender.bot,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }

  // ── Add loading bubble ────────────────────────────────
  void _addLoadingBubble() {
    setState(() {
      _messages.add(ChatMessage(
        text: '',
        sender: MessageSender.bot,
        timestamp: DateTime.now(),
        isLoading: true,
      ));
    });
    _scrollToBottom();
  }

  // ── Remove loading bubble ─────────────────────────────
  void _removeLoadingBubble() {
    setState(() {
      _messages.removeWhere((m) => m.isLoading);
    });
  }

  // ── Scroll to latest message ──────────────────────────
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }




  // ── Load user data from Firebase ──────────────────────
  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isLoggedIn = true;
      _userEmail = user.email ?? '';
    });

    try {
      // ── Get user profile ───────────────────────────
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _userName = data['fullName'] ?? '';
          _userCountry = data['country'] ?? '';
          _defaultCurrency = data['defaultCurrency'] ?? 'USD';
        });
      }

      // ── Get last 5 conversions from history ────────
      final historySnap = await FirebaseFirestore.instance
          .collection('conversions')
          .where('uid', isEqualTo: user.uid) // ← uid not userId
          .orderBy('date', descending: true) // ← date not timestamp
          .limit(5)
          .get();

      setState(() {
        _recentHistory = historySnap.docs
            .map((d) => d.data())
            .toList();
      });

    } catch (e) {
      // silently fail — bot still works without user data
    }
  }
// ── Handle send ───────────────────────────────────────
  Future<void> _handleSend([String? quickReply]) async {
    final text = quickReply ?? _inputController.text.trim();
    if (text.isEmpty || _isLoading) return;

    // ── Add user message ───────────────────────────────
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        sender: MessageSender.user,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
      _showQuickReplies = false;
    });
    _inputController.clear();
    _scrollToBottom();

    // ── Show loading dots ──────────────────────────────
    _addLoadingBubble();

    // ── Run Groq answer + route detection together ─────
    final results = await Future.wait([

      // Call 1 — get answer
      _groqService.sendMessage(
        text,
        userData: {
          'isLoggedIn': _isLoggedIn,
          'name': _userName,
          'email': _userEmail,
          'country': _userCountry,
          'defaultCurrency': _defaultCurrency,
          'history': _recentHistory.isEmpty
              ? 'No recent conversions found'
              : _recentHistory.map((h) =>
          '${h['amount']} ${h['from']} = ${h['result']} ${h['to']}'
          ).toList().toString(),
        },
      ),

      // Call 2 — detect route (runs at same time)
      _groqService.detectRoute(text),
    ]);

    final answer = results[0] as String;
    String? detectedRoute = results[1] as String?;

    // ── Check login for restricted routes ──────────────
    const restrictedRoutes = [
      '/history',
      '/alerts',
      '/profile',
      '/settings',
      '/feedback',
    ];

    String? routeLabel;
    if (detectedRoute != null) {
      final isRestricted = restrictedRoutes.contains(detectedRoute);
      if (isRestricted && !_isLoggedIn) {
        // ── Redirect to login if not logged in ─────────
        detectedRoute = '/login';
        routeLabel = 'Login First';
      } else {
        // ── Set label based on route ───────────────────
        routeLabel = _getRouteLabel(detectedRoute);
      }
    }

    // ── Remove loading + show answer ───────────────────
    _removeLoadingBubble();
    setState(() {
      _isLoading = false;
      _messages.add(ChatMessage(
        text: answer,
        sender: MessageSender.bot,
        timestamp: DateTime.now(),
        actionLabel: routeLabel,
        actionRoute: detectedRoute,
      ));
    });
    _scrollToBottom();
  }

// ── Get button label from route ───────────────────────
  String _getRouteLabel(String route) {
    const labels = {
      '/login': 'Go to Login',
      '/signup': 'Go to Sign Up',
      '/conversion': 'Open Converter',
      '/history': 'View History',
      '/alerts': 'Open Rate Alerts',
      '/news': 'Read News',
      '/currencies': 'View Currencies',
      '/profile': 'Open Profile',
      '/settings': 'Open Settings',
      '/help-center': 'Open Help Center',
      '/feedback': 'Send Feedback',
    };
    return labels[route] ?? 'Open';
  }







  // ── Detect route from user message ────────────────────
// ── Detect route from user message ────────────────────
  Map<String, String>? _detectRoute(String message) {
    final input = message.toLowerCase();

    // ── Public routes — no login needed ───────────────
    if (input.contains('login') || input.contains('sign in') || input.contains('log in')) {
      return {'route': '/login', 'label': 'Go to Login'};
    }
    if (input.contains('sign up') || input.contains('signup') || input.contains('register') || input.contains('create account')) {
      return {'route': '/signup', 'label': 'Go to Sign Up'};
    }
    if (input.contains('convert') || input.contains('conversion') || input.contains('exchange')) {
      return {'route': '/conversion', 'label': 'Open Converter'};
    }
    if (input.contains('news') || input.contains('market news') || input.contains('financial news')) {
      return {'route': '/news', 'label': 'Read News'};
    }
    if (input.contains('currencies') || input.contains('currency list') || input.contains('all currencies')) {
      return {'route': '/currencies', 'label': 'View Currencies'};
    }
    if (input.contains('help') || input.contains('support') || input.contains('guide')) {
      return {'route': '/help-center', 'label': 'Open Help Center'};
    }

    // ── Restricted routes — login required ────────────
    if (input.contains('history') || input.contains('past conversion') || input.contains('previous')) {
      return _isLoggedIn
          ? {'route': '/history', 'label': 'View History'}
          : {'route': '/login', 'label': 'Login to View History'};
    }
    if (input.contains('alert') || input.contains('rate alert') || input.contains('notification')) {
      return _isLoggedIn
          ? {'route': '/alerts', 'label': 'Open Rate Alerts'}
          : {'route': '/login', 'label': 'Login to Set Alerts'};
    }
    if (input.contains('profile') || input.contains('my account') || input.contains('edit profile')) {
      return _isLoggedIn
          ? {'route': '/profile', 'label': 'Open Profile'}
          : {'route': '/login', 'label': 'Login to View Profile'};
    }
    if (input.contains('settings') || input.contains('dark mode') || input.contains('theme')) {
      return _isLoggedIn
          ? {'route': '/settings', 'label': 'Open Settings'}
          : {'route': '/login', 'label': 'Login to Access Settings'};
    }
    if (input.contains('feedback') || input.contains('report') || input.contains('suggestion')) {
      return _isLoggedIn
          ? {'route': '/feedback', 'label': 'Send Feedback'}
          : {'route': '/login', 'label': 'Login to Send Feedback'};
    }

    return null; // ← no screen detected
  }










  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ── AppBar ────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.4),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.currency_exchange,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CurrenSee Assistant',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  'Always here to help',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Column(
        children: [

          // ── Messages list ─────────────────────────────
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(message: _messages[index]);
              },
            ),
          ),

          // ── Quick replies ─────────────────────────────
          if (_showQuickReplies) ...[
            const SizedBox(height: 8),
            QuickReplies(onTap: _handleSend),
            const SizedBox(height: 8),
          ],

          // ── Input field ───────────────────────────────
          ChatInput(
            controller: _inputController,
            onSend: _handleSend,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}