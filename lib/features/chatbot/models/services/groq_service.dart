import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {

  // Set GROQ_API_KEY in your environment or replace this with your key locally (do not commit the key)
  static const String _apiKey = String.fromEnvironment('GROQ_API_KEY', defaultValue: '');

  static const String _url =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String _systemPrompt = '''
You are a helpful assistant for CurrenSee, a currency exchange mobile app.

You can help users with:
- How to use the app (convert currency, set alerts, view history)
- Currency related questions (exchange rates, best currencies, travel tips)
- Basic financial guidan  ce about currencies

CurrenSee app features:
- Live currency conversion (170+ currencies)
- Rate alerts (get notified when rate hits target)
- Currency news feed
- Historical rate charts (7 and 30 days)
- Conversion history
- Default currency preferences

Keep answers short and clear. Be friendly and helpful.
''';

  Future<String> sendMessage(
      String userMessage, {
        Map<String, dynamic>? userData, // ← add this
      }) async {
    try {

      // ── Build dynamic system prompt ────────────────
      String userContext = '';
      if (userData != null && userData['isLoggedIn'] == true) {
        userContext = '''

Current User Information:
- Name: ${userData['name']}
- Email: ${userData['email']}
- Country: ${userData['country']}
- Default Currency: ${userData['defaultCurrency']}
- Recent Conversions: ${userData['history']}

When the user asks about their account, history, or personal data use the above information to give a personalized response.
''';
      }

      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile',
          'max_tokens': 400,
          'messages': [
            {
              'role': 'system',
              'content': _systemPrompt + userContext, // ← inject user data
            },
            {
              'role': 'user',
              'content': userMessage,
            },
          ],
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      } else {
        return 'Sorry, I could not get a response. Please try again.';
      }

    } catch (e) {
      return 'No internet connection or service unavailable.';
    }
  }

  // ── Detect intent and route from user message ─────────
  Future<String?> detectRoute(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile',
          'max_tokens': 10,
          'messages': [
            {
              'role': 'system',
              'content': '''You are a route detector for a currency exchange app.
Based on the user message, return ONLY one of these exact route names if the user is asking about that screen, otherwise return NONE:

/login
/signup
/conversion
/history
/alerts
/news
/currencies
/profile
/settings
/help-center
/feedback

Rules:
- Return ONLY the route string or NONE
- No explanation, no punctuation, nothing else
- If user asks about converting, exchanging money → /conversion
- If user asks about past conversions, history → /history
- If user asks about rate alerts, notifications → /alerts
- If user asks about news, market updates → /news
- If user asks about currency list, all currencies → /currencies
- If user asks about profile, account, personal info → /profile
- If user asks about settings, dark mode, preferences → /settings
- If user asks about help, support, guides → /help-center
- If user asks about feedback, report, suggestion → /feedback
- If user asks about login, sign in → /login
- If user asks about signup, register, create account → /signup
- If unrelated to any screen → NONE''',
            },
            {
              'role': 'user',
              'content': userMessage,
            },
          ],
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final result = data['choices'][0]['message']['content']
            .toString()
            .trim();

        // ── Return route only if valid ─────────────────
        if (result == 'NONE' || !result.startsWith('/')) return null;
        return result;
      }
      return null;
    } catch (e) {
      return null;
    }
  }










}