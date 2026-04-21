import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../services/admin_service.dart';
import '../widgets/stat_card.dart';
import 'admin_users_screen.dart';
import 'admin_conversions_screen.dart';
import 'admin_alerts_screen.dart';
import 'admin_feedback_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminService _adminService = AdminService();
  int _selectedTab = 0;

  // ── Stats ─────────────────────────────────────────────
  int _totalUsers = 0;
  int _totalConversions = 0;
  int _totalAlerts = 0;
  int _totalFeedback = 0;
  int _todayConversions = 0;
  Map<String, int> _topPairs = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  // ── Load all stats ────────────────────────────────────
  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      _adminService.getTotalUsers(),
      _adminService.getTotalConversions(),
      _adminService.getTotalAlerts(),
      _adminService.getTotalFeedback(),
      _adminService.getTodayConversions(),
      _adminService.getTopCurrencyPairs(),
    ]);
    setState(() {
      _totalUsers       = results[0] as int;
      _totalConversions = results[1] as int;
      _totalAlerts      = results[2] as int;
      _totalFeedback    = results[3] as int;
      _todayConversions = results[4] as int;
      _topPairs         = results[5] as Map<String, int>;
      _isLoading        = false;
    });
  }

  // ── Get title based on tab ────────────────────────────
  String _getTitle() {
    switch (_selectedTab) {
      case 0: return 'Admin Dashboard';
      case 1: return 'Manage Users';
      case 2: return 'Conversions Log';
      case 3: return 'Rate Alerts';
      case 4: return 'User Feedback';
      default: return 'Admin Panel';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ── AppBar ────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.home,
                (route) => false,
          ),
        ),
        title: Text(
          _getTitle(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_selectedTab == 0)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadStats,
            ),
        ],
      ),

      // ── Body tabs ─────────────────────────────────────
      body: IndexedStack(
        index: _selectedTab,
        children: [
          // Tab 0 — Dashboard
          _buildDashboardTab(),
          // Tab 1 — Users
          const AdminUsersScreen(embedded: true),
          // Tab 2 — Conversions
          const AdminConversionsScreen(embedded: true),
          // Tab 3 — Alerts
          const AdminAlertsScreen(embedded: true),
          // Tab 4 — Feedback
          const AdminFeedbackScreen(embedded: true),
        ],
      ),

      // ── Bottom Navigation ─────────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (index) => setState(() => _selectedTab = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).cardColor,
        selectedItemColor: const Color(0xFF1A73E8),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.currency_exchange_outlined),
            activeIcon: Icon(Icons.currency_exchange),
            label: 'Conversions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.rate_review_outlined),
            activeIcon: Icon(Icons.rate_review),
            label: 'Feedback',
          ),
        ],
      ),
    );
  }

  // ── Dashboard tab content ─────────────────────────────
  Widget _buildDashboardTab() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF1A73E8),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF1A73E8),
      onRefresh: _loadStats,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Welcome banner ─────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A73E8),
                borderRadius: BorderRadius.circular(16), 
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A73E8).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, Admin!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'CurrenSee Management Panel',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Overview title ─────────────────────────
            _buildSectionTitle('Overview'),
            const SizedBox(height: 12),

            // ── Row 1 — Users + Conversions ────────────
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Users',
                    value: '$_totalUsers',
                    icon: Icons.people_outline,
                    color: const Color(0xFF1A73E8),
                    subtitle: 'Registered',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    title: 'Conversions',
                    value: '$_totalConversions',
                    icon: Icons.currency_exchange,
                    color: const Color(0xFF34A853),
                    subtitle: 'All time',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Row 2 — Today + Alerts ─────────────────
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Today',
                    value: '$_todayConversions',
                    icon: Icons.today_outlined,
                    color: const Color(0xFFFF6D00),
                    subtitle: 'Conversions',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    title: 'Alerts',
                    value: '$_totalAlerts',
                    icon: Icons.notifications_outlined,
                    color: const Color(0xFFFBBC04),
                    subtitle: 'Active',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Feedback full width ────────────────────
            StatCard(
              title: 'Feedback',
              value: '$_totalFeedback',
              icon: Icons.rate_review_outlined,
              color: const Color(0xFF9C27B0),
              subtitle: 'User reviews submitted',
            ),

            const SizedBox(height: 20),

            // ── Top currency pairs ─────────────────────
            if (_topPairs.isNotEmpty) ...[
              _buildSectionTitle('Top Currency Pairs'),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF1A73E8).withOpacity(0.3),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                      const Color(0xFF1A73E8).withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: _topPairs.entries.map((entry) {
                    final index =
                    _topPairs.keys.toList().indexOf(entry.key);
                    final isLast = index == _topPairs.length - 1;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [

                              // ── Rank ────────────────
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A73E8)
                                      .withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Color(0xFF1A73E8),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              // ── Pair name ────────────
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                              // ── Count badge ──────────
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF34A853)
                                      .withOpacity(0.1),
                                  borderRadius:
                                  BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF34A853)
                                        .withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  '${entry.value}x',
                                  style: const TextStyle(
                                    color: Color(0xFF34A853),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isLast)
                          Divider(
                            height: 1,
                            color: Theme.of(context).dividerColor,
                          ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ── Section title ─────────────────────────────────────
  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
        letterSpacing: 1,
      ),
    );
  }
}