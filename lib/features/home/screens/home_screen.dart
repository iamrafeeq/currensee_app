import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/auth_guard.dart';
import '../../alerts/services/alert_service.dart';
import '../../auth/screens/history_screen.dart';
import '../../conversion/screens/conversion_screen.dart';
import '../../currencies/screens/currency_list_screen.dart';
import '../../news/services/news_service.dart';
// import '../../news/screens/news_detail_screen.dart';
import '../services/chart_service.dart';
import 'news_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  //  User
  String _userName = 'User';
  String _userEmail = '';
  bool _isLoggedIn = false;

  //  Nav
  int _selectedTab = 0;

  // News
  List<NewsArticle> _articles = [];
  bool _newsLoading = true;

  //  Chart
  final ChartService _chartService = ChartService();

  List<ChartDataPoint> _chartData = [];

  bool _chartLoading = false;

  Currency? _chartFromCurrency;

  Currency? _chartToCurrency;
  int _activeAlertsCount = 0;
  double _currentRate = 0;
  Timer? _alertTimer;
  final AlertService _alertService = AlertService();
  @override
  void initState() {
    super.initState();
    final alertService = AlertService();
    alertService.initNotifications();
    alertService.checkAlerts(); // ← add this
    // Auth listener
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _loadUserData();
      } else {
        setState(() {
          _isLoggedIn = false;
          _userName = 'User';
          _userEmail = '';
        });
      }
    });

    // Set default chart currencies
    final currencies = CurrencyService().getAll();

    _chartFromCurrency = currencies.firstWhere((c) => c.code == 'USD');

    _chartToCurrency = currencies.firstWhere((c) => c.code == 'PKR');

    _loadNews();
    _loadChartData();
  }

  // ── Init alerts ───────────────────────────────────────
  Future<void> _initAlerts() async {
    // Init notifications
    await _alertService.initNotifications();

    // Check immediately on app open
    await _alertService.checkAlerts();

    // Check every 5 minutes while app is open
    _alertTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
      await _alertService.checkAlerts();
    });
  }

  void dispose() {
    _alertTimer?.cancel();
    super.dispose();
  }

  // ── Load active alerts count ──────────────────────────
  Future<void> _loadAlertCount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    FirebaseFirestore.instance
        .collection('alerts')
        .where('uid', isEqualTo: user.uid)
        .where('isTriggered', isEqualTo: false)
        .snapshots()
        .listen((snapshot) {
          setState(() {
            _activeAlertsCount = snapshot.docs.length;
          });
        });
  }

  // ── Load user data
  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => _isLoggedIn = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        await FirebaseAuth.instance.signOut();
        setState(() {
          _isLoggedIn = false;
          _userName = 'User';
          _userEmail = '';
        });
        return;
      }

      setState(() {
        _isLoggedIn = true;
        _userName = doc.data()?['fullName'] ?? 'User';
        _userEmail = doc.data()?['email'] ?? user.email ?? '';
      });
      _loadAlertCount(); // ← add this
    } catch (e) {
      print('Error loading user: $e');
    }
  }

  //  Load news
  Future<void> _loadNews() async {
    setState(() => _newsLoading = true);
    final articles = await NewsService().getCurrencyNews();
    setState(() {
      _articles = articles;
      _newsLoading = false;
    });
  }

  //  Load chart data
  Future<void> _loadChartData() async {
    if (_chartFromCurrency == null || _chartToCurrency == null) return;

    setState(() {
      _chartLoading = true;
      _chartData = [];
    });

    final data = await _chartService.getWeeklyRates(
      from: _chartFromCurrency!.code,
      to: _chartToCurrency!.code,
    );

    setState(() {
      _chartLoading = false;
      _chartData = data;
      if (data.isNotEmpty) {
        _currentRate = data.last.rate;
      }
    });
  }

  //
  // Format date

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //
      //AppBar
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8), // ← always blue
        elevation: 0,
        title: const Text(
          'CurrenSee',
          style: TextStyle(
            color: Colors.white, // ← always white
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),



        iconTheme: const IconThemeData(color: Colors.white), // ← always white
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                color: Colors.white, // ← always white
                onPressed: () {
                  if (_isLoggedIn) {
                    Navigator.pushNamed(context, AppRoutes.alerts);
                  } else {
                    AuthGuard.check(context);
                  }
                },
              ),

              // ── Badge ─────────────────────────────────────
              if (_isLoggedIn && _activeAlertsCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      _activeAlertsCount > 9 ? '9+' : '$_activeAlertsCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

// ── Drawer ────────────────────────────────────────────
      drawer: Drawer(
        backgroundColor: Theme.of(context).cardColor,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1A73E8)),
              accountName: Text(
                _isLoggedIn ? _userName : 'Guest User',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              accountEmail: Text(
                _isLoggedIn ? _userEmail : 'Not logged in',
                style: const TextStyle(fontSize: 13),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Theme.of(context).cardColor,
                child: Icon(
                  _isLoggedIn ? Icons.person : Icons.person_outline,
                  color: const Color(0xFF1A73E8),
                  size: 38,
                ),
              ),
            ),

            // ── Guest buttons ──────────────────────────────
            if (!_isLoggedIn) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A73E8),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.login);
                    },
                    child: const Text('Login'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1A73E8),
                      side: const BorderSide(color: Color(0xFF1A73E8)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.signup);
                    },
                    child: const Text('Sign Up'),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Divider(),
            ],

            // ── Profile ────────────────────────────────────
            if (_isLoggedIn) ...[
              ListTile(
                leading: const Icon(
                  Icons.person_outline,
                  color: Color(0xFF1A73E8),
                ),
                title: const Text('My Profile'),
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.pushNamed(context, AppRoutes.profile);
                  _loadUserData();
                },
              ),
            ],

            // ── Settings ───────────────────────────────────
            if (_isLoggedIn) ...[
              ListTile(
                leading: const Icon(
                  Icons.settings_outlined,
                  color: Color(0xFF1A73E8),
                ),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRoutes.settings);
                },
              ),
            ],

            // ── Exchange Rate Info — no login needed ───────
            ListTile(
              leading: const Icon(
                  Icons.info_outline, color: Color(0xFF1A73E8)),
              title: const Text('Exchange Rate Info'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.exchangeInfo);
              },
            ),

            // ── Rate Alerts ────────────────────────────────
            if (_isLoggedIn) ...[
              ListTile(
                leading: const Icon(
                  Icons.notifications_active_outlined,
                  color: Color(0xFF1A73E8),
                ),
                title: const Text('Rate Alerts'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRoutes.alerts);
                },
              ),
            ],

            // ── Help Center ────────────────────────────────
            ListTile(
              leading: const Icon(
                  Icons.help_outline, color: Color(0xFF1A73E8)),
              title: const Text('Help Center'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.helpCenter);
              },
            ),

            // ── Admin Panel — only shows for admin role ────
            FutureBuilder<DocumentSnapshot?>(
              future: FirebaseAuth.instance.currentUser != null
                  ? FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser!.uid)
                  .get()
                  : Future.value(null),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox.shrink();
                final data =
                snapshot.data?.data() as Map<String, dynamic>?;
                final isAdmin = data?['role'] == 'admin';
                if (!isAdmin) return const SizedBox.shrink();

                return Column(
                  children: [
                    const Divider(height: 1), // ← fixed
                    ListTile(
                      leading: const Icon(
                        Icons.admin_panel_settings,
                        color: Color(0xFF1A73E8),
                      ),
                      title: const Text(
                        'Admin Panel',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A73E8),
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(
                          context,
                          AppRoutes.adminDashboard,
                        );
                      },
                    ),
                  ],
                );
              },
            ),

            // ── Logout ─────────────────────────────────────
            if (_isLoggedIn) ...[
              const Spacer(),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await FirebaseAuth.instance.signOut();
                  setState(() {
                    _isLoggedIn = false;
                    _userName = 'User';
                    _userEmail = '';
                  });
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.home,
                        (route) => false,
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),

      // drawer end here

      //  Body
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildHomeTab(context),
          _buildNewsTab(context),
          _buildConvertTab(),
          _buildCurrenciesTab(context),
          _buildHistoryTab(context),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A73E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
          side: BorderSide(color: Colors.black.withOpacity(0.3), width: 2),
        ),
        onPressed: () => Navigator.pushNamed(context, AppRoutes.chatbot),
        child: const Icon(Icons.chat_outlined, color: Colors.white),
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        onTap: (index) {
          if (index == 4 && !_isLoggedIn) {
            AuthGuard.check(context);
            return;
          }
          setState(() => _selectedTab = index);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).cardColor,
        selectedItemColor: const Color(0xFF1A73E8),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.newspaper_outlined),
            activeIcon: Icon(Icons.newspaper),
            label: 'News',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.currency_exchange_outlined),
            activeIcon: Icon(Icons.currency_exchange),
            label: 'Convert',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_outlined),
            activeIcon: Icon(Icons.list),
            label: 'Currencies List', // ← changed from History
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }

  // Tab 0: Home
  Widget _buildHomeTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // end
          const SizedBox(height: 24),

          // Quick actions
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.notifications_active_outlined,
                  label: 'Rate Alerts',
                  color: const Color(0xFFFBBC04),
                  onTap: () {
                    if (AuthGuard.check(context)) {
                      Navigator.pushNamed(context, AppRoutes.alerts);
                    }
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _QuickActionCard(
                  icon: Icons.newspaper_outlined,
                  label: 'News',
                  color: const Color(0xFFEA4335),
                  onTap: () => setState(() => _selectedTab = 1),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Market Trend ─────────────────────────────────
          const Text(
            'Market Trend',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF1A73E8).withOpacity(0.6), // ← added
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Currency selectors ──────────────────────────
                Row(
                  children: [
                    // From
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          showCurrencyPicker(
                            context: context,
                            showFlag: true,
                            showCurrencyName: true,
                            showCurrencyCode: true,
                            onSelect: (Currency currency) {
                              setState(() => _chartFromCurrency = currency);
                              _loadChartData();
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(
                                0xFF1A73E8,
                              ).withOpacity(0.6), // ← added
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _chartFromCurrency?.flag ?? '🌍',
                                style: const TextStyle(fontSize: 15),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _chartFromCurrency?.name ?? '',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF1A73E8),
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.arrow_forward,
                        color: Color(0xFF1A73E8),
                        size: 20,
                      ),
                    ),

                    // To
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          showCurrencyPicker(
                            context: context,
                            showFlag: true,
                            showCurrencyName: true,
                            showCurrencyCode: true,
                            onSelect: (Currency currency) {
                              setState(() => _chartToCurrency = currency);
                              _loadChartData();
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(
                                0xFF1A73E8,
                              ).withOpacity(0.6), // ← added
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _chartToCurrency?.flag ?? '🌍',
                                style: const TextStyle(fontSize: 15),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Text(
                                    //   _chartToCurrency?.code ?? 'PKR',
                                    //   style: const TextStyle(
                                    //     fontWeight: FontWeight.bold,
                                    //     fontSize: 14,
                                    //   ),
                                    // ),
                                    Text(
                                      _chartToCurrency?.name ?? '',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF1A73E8),
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Live rate ─────────────────────────────────────
                if (_currentRate > 0)
                  Row(
                    children: [
                      Text(
                        '1 ${_chartFromCurrency?.code} = $_currentRate ${_chartToCurrency?.code}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A73E8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 16),

                // ── Chart ─────────────────────────────────────────
                if (_chartLoading)
                  const SizedBox(
                    height: 160,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1A73E8),
                      ),
                    ),
                  )
                else if (_chartData.isEmpty)
                  const SizedBox(
                    height: 160,
                    child: Center(
                      child: Text(
                        'Could not load chart data',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 160,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: Theme.of(context).dividerColor,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= _chartData.length)
                                  return const Text('');
                                return Text(
                                  _chartData[index].date,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _chartData
                                .asMap()
                                .entries
                                .map(
                                  (e) => FlSpot(e.key.toDouble(), e.value.rate),
                                )
                                .toList(),
                            isCurved: true,
                            color: const Color(0xFF1A73E8),
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, bar, index) =>
                                  FlDotCirclePainter(
                                    radius: 3,
                                    color: Theme.of(context).cardColor,
                                    strokeWidth: 2,
                                    strokeColor: const Color(0xFF1A73E8),
                                  ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: const Color(0xFF1A73E8).withOpacity(0.08),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 8),

                const Center(
                  child: Text(
                    '7 Day Trend',
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ── Tab 1: News ─────────────────────────────────────────
  Widget _buildNewsTab(BuildContext context) {
    if (_newsLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF1A73E8)),
            SizedBox(height: 16),
            Text(
              'Loading latest news...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.newspaper_outlined,
              size: 64,
              color: Colors.grey.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            const Text(
              'No news available',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A73E8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _loadNews,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF1A73E8),
      onRefresh: _loadNews,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _articles.length,
        itemBuilder: (context, index) {
          return _buildNewsCard(context, _articles[index]);
        },
      ),
    );
  }

  // ── Tab 2: Convert ──────────────────────────────────────
  Widget _buildConvertTab() {
    return const ConversionScreen();
  }

  // ── Tab 3: History ──────────────────────────────────────
  Widget _buildHistoryTab(BuildContext context) {
    if (!_isLoggedIn) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outline,
                size: 64,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Login Required',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Login to view your conversion history',
              style: TextStyle(color: Colors.grey, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A73E8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 14,
                ),
              ),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              child: const Text(
                'Login',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    // ← Just call the separate file
    return const HistoryScreen();
  }

  // News card
  Widget _buildNewsCard(BuildContext context, NewsArticle article) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NewsDetailScreen(article: article),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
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

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: CachedNetworkImage(
                  imageUrl: article.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 180,
                    color: const Color(0xFF1A73E8).withOpacity(0.1),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1A73E8),
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 100,
                    color: const Color(0xFF1A73E8).withOpacity(0.05),
                    child: const Center(
                      child: Icon(
                        Icons.newspaper,
                        color: Colors.grey,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A73E8).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          article.source,
                          style: const TextStyle(
                            color: Color(0xFF1A73E8),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatDate(article.publishedAt),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    article.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 6),

                  Text(
                    article.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 10),

                  const Row(
                    children: [
                      Spacer(),
                      Text(
                        'Read more',
                        style: TextStyle(
                          color: Color(0xFF1A73E8),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 10,
                        color: Color(0xFF1A73E8),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrenciesTab(BuildContext context) {
    return const CurrencyListScreen();
  }
}

// ── Reusable quick action card ────────────────────────────
class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.6), // ← colored border
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1), // ← colored shadow
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12), // ← light tint circle
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
