import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = true;
  bool _isSaving = false;

  // ── Notification toggles ──────────────────────────────
  bool _rateAlerts = true;
  bool _newsAlerts = true;
  bool _conversionSummary = true;
  bool _appUpdates = true;
  bool _marketTrends = false;
  bool _weeklyReport = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // ── Load from Firestore ───────────────────────────────
  Future<void> _loadPreferences() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        final prefs = data['notificationPrefs'] as Map<String, dynamic>?;

        if (prefs != null) {
          setState(() {
            _rateAlerts = prefs['rateAlerts'] ?? true;
            _newsAlerts = prefs['newsAlerts'] ?? true;
            _conversionSummary = prefs['conversionSummary'] ?? true;
            _appUpdates = prefs['appUpdates'] ?? true;
            _marketTrends = prefs['marketTrends'] ?? false;
            _weeklyReport = prefs['weeklyReport'] ?? false;
          });
        }
      }
    } catch (e) {
      print('Error loading prefs: $e');
    }

    setState(() => _isLoading = false);
  }

  // ── Save to Firestore ─────────────────────────────────
  Future<void> _savePreferences() async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'notificationPrefs': {
          'rateAlerts': _rateAlerts,
          'newsAlerts': _newsAlerts,
          'conversionSummary': _conversionSummary,
          'appUpdates': _appUpdates,
          'marketTrends': _marketTrends,
          'weeklyReport': _weeklyReport,
        },
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preferences saved!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save. Try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        elevation: 0,
        title: const Text(
          'Notification Preferences',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Save button in appbar
          _isSaving
              ? const Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
          )
              : TextButton(
            onPressed: _savePreferences,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF1A73E8),
        ),
      )
          : SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Info banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A73E8).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF1A73E8).withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Color(0xFF1A73E8),
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Choose which notifications you want to receive.',
                            style: TextStyle(
                              color: const Color(0xFF1A73E8)
                                  .withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Alerts ───────────────────────
                  _buildSectionTitle(
                    'Rate & Market',
                    Icons.show_chart,
                  ),
                  const SizedBox(height: 10),
                  _buildPreferenceCard(
                    context,
                    children: [
                      _buildToggle(
                        icon: Icons.notifications_active_outlined,
                        iconColor: const Color(0xFF1A73E8),
                        title: 'Rate Alerts',
                        subtitle:
                        'Get notified when your rate alert triggers',
                        value: _rateAlerts,
                        onChanged: (val) =>
                            setState(() => _rateAlerts = val),
                      ),
                      _buildDivider(context),
                      _buildToggle(
                        icon: Icons.trending_up,
                        iconColor: const Color(0xFF34A853),
                        title: 'Market Trends',
                        subtitle:
                        'Daily updates on significant market movements',
                        value: _marketTrends,
                        onChanged: (val) =>
                            setState(() => _marketTrends = val),
                      ),
                      _buildDivider(context),
                      _buildToggle(
                        icon: Icons.bar_chart,
                        iconColor: const Color(0xFF9C27B0),
                        title: 'Weekly Report',
                        subtitle:
                        'Weekly summary of exchange rate changes',
                        value: _weeklyReport,
                        onChanged: (val) =>
                            setState(() => _weeklyReport = val),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Activity ─────────────────────
                  _buildSectionTitle(
                    'Activity',
                    Icons.history,
                  ),
                  const SizedBox(height: 10),
                  _buildPreferenceCard(
                    context,
                    children: [
                      _buildToggle(
                        icon: Icons.currency_exchange,
                        iconColor: const Color(0xFF00897B),
                        title: 'Conversion Summary',
                        subtitle:
                        'Receive a summary after each conversion',
                        value: _conversionSummary,
                        onChanged: (val) =>
                            setState(() => _conversionSummary = val),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── General ──────────────────────
                  _buildSectionTitle(
                    'General',
                    Icons.settings_outlined,
                  ),
                  const SizedBox(height: 10),
                  _buildPreferenceCard(
                    context,
                    children: [
                      _buildToggle(
                        icon: Icons.newspaper_outlined,
                        iconColor: const Color(0xFFEA4335),
                        title: 'News Alerts',
                        subtitle:
                        'Breaking currency market news updates',
                        value: _newsAlerts,
                        onChanged: (val) =>
                            setState(() => _newsAlerts = val),
                      ),
                      _buildDivider(context),
                      _buildToggle(
                        icon: Icons.system_update_outlined,
                        iconColor: const Color(0xFF607D8B),
                        title: 'App Updates',
                        subtitle:
                        'Important app updates and new features',
                        value: _appUpdates,
                        onChanged: (val) =>
                            setState(() => _appUpdates = val),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A73E8),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _isSaving ? null : _savePreferences,
                      child: _isSaving
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                          : const Text(
                        'Save Preferences',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Section title ─────────────────────────────────────
  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1A73E8), size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ── Preference card ───────────────────────────────────
  Widget _buildPreferenceCard(BuildContext context, {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // ── Toggle row ────────────────────────────────────────
  Widget _buildToggle({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Row(
        children: [

          // Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),

          const SizedBox(width: 12),

          // Title + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Toggle
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF1A73E8),
          ),
        ],
      ),
    );
  }

  // ── Divider ───────────────────────────────────────────
  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(context).dividerColor,
    );
  }
}
