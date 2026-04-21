import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _expandedIndex;
  final ScrollController _scrollController = ScrollController();
  // ── FAQ Data ──────────────────────────────────────────
  final List<Map<String, String>> _faqs = [
    {
      'question': 'How do I convert currency?',
      'answer':
      'Go to the Convert tab at the bottom. Select your base and target currency using the picker with flags and search. Type your amount and the result updates automatically in real time.',
    },
    {
      'question': 'How do I set a rate alert?',
      'answer':
      'You need to be logged in. Tap the bell icon or go to Rate Alerts from the home screen. Tap the + button, select your currency pair, choose Above or Below, enter your target rate and tap Save Alert.',
    },
    {
      'question': 'How do I view my conversion history?',
      'answer':
      'Your conversions are saved automatically. Go to the History tab at the bottom. You must be logged in to view history.',
    },
    {
      'question': 'How do I set a default currency?',
      'answer':
      'Go to Profile from the drawer. Scroll to Preferences section. Tap Default Base Currency and select your preferred currency. It will be auto-selected next time you open the converter.',
    },
    {
      'question': 'How do I search for a currency?',
      'answer':
      'Go to the Currencies tab at the bottom. Use the search bar to find by name, code, or symbol. Use All, A-Z, or Z-A filters to sort.',
    },
    {
      'question': 'Why is my rate alert not triggering?',
      'answer':
      'Rate alerts are checked when you open the app. Tap the refresh button on the Rate Alerts screen to manually check now.',
    },
    {
      'question': 'How do I view exchange rate trends?',
      'answer':
      'Go to the drawer menu and tap Exchange Rate Info. Select your currency pair and choose 7 Days or 30 Days to see the historical trend chart.',
    },
    {
      'question': 'Can I use the app without logging in?',
      'answer':
      'Yes! Currency Conversion, Currency List, News, and Exchange Rate Info work without login. History, Rate Alerts, and Preferences require an account.',
    },
    {
      'question': 'How do I delete my account?',
      'answer':
      'Go to Profile from the drawer. Scroll to Danger Zone and tap Delete My Account. This permanently deletes your account and all data.',
    },
    {
      'question': 'How do I change my password?',
      'answer':
      'Go to Profile from the drawer. Scroll to Change Password. Enter your current password and new password, then tap Change Password.',
    },
    {
      'question': 'How accurate are the exchange rates?',
      'answer':
      'Exchange rates are fetched in real time from ExchangeRate-API which provides live market data. Rates are updated every time you open the converter.',
    },
    {
      'question': 'How do I read currency news?',
      'answer':
      'Go to the News tab at the bottom. Tap any article to read the full details. Pull down to refresh and get the latest news.',
    },
  ];

  // ── User Guide Data
  final List<Map<String, dynamic>> _guides = [
    {
      'icon': Icons.rocket_launch_outlined,
      'title': 'Getting Started',
      'description':
      'Create an account or browse as guest. Explore the home screen with quick actions, market trend chart and latest news.',
      'color': const Color(0xFF1A73E8),
      'steps': [
        'Download and open CurrenSee',
        'Sign up or continue as guest',
        'Explore the home screen',
        'Use quick action cards to navigate',
      ],
    },
    {
      'icon': Icons.currency_exchange,
      'title': 'Currency Converter',
      'description':
      'Select currencies with flags and search. Type amount for instant real-time conversion without pressing any button.',
      'color': const Color(0xFF34A853),
      'steps': [
        'Tap the Convert tab',
        'Select base and target currency',
        'Type your amount',
        'Result updates instantly',
      ],
    },
    {
      'icon': Icons.notifications_active_outlined,
      'title': 'Rate Alerts',
      'description':
      'Set alerts for any currency pair. Get notified when rate goes above or below your target threshold.',
      'color': const Color(0xFFFBBC04),
      'steps': [
        'Login to your account',
        'Go to Rate Alerts',
        'Tap + to add new alert',
        'Set currency pair and target',
      ],
    },
    {
      'icon': Icons.history,
      'title': 'Conversion History',
      'description':
      'All conversions saved automatically. View past conversions with date, rate, and amounts anytime.',
      'color': const Color(0xFF9C27B0),
      'steps': [
        'Login to your account',
        'Go to History tab',
        'View all past conversions',
        'See date, rate and amounts',
      ],
    },
    {
      'icon': Icons.newspaper_outlined,
      'title': 'Currency News',
      'description':
      'Stay updated with latest currency market news from global sources. Tap any article to read details.',
      'color': const Color(0xFFEA4335),
      'steps': [
        'Go to News tab',
        'Browse latest articles',
        'Tap to read full details',
        'Pull down to refresh',
      ],
    },
    {
      'icon': Icons.list_alt_outlined,
      'title': 'Currency List',
      'description':
      'Browse 170+ world currencies with flags, codes and symbols. Search and filter to find any currency fast.',
      'color': const Color(0xFF00897B),
      'steps': [
        'Go to Currencies tab',
        'Browse all currencies',
        'Search by name or code',
        'Filter A-Z or Z-A',
      ],
    },
    {
      'icon': Icons.show_chart,
      'title': 'Exchange Rate Info',
      'description':
      'View detailed rate info with 7 or 30 day historical charts. See high, low, average and change percentage.',
      'color': const Color(0xFFFF6D00),
      'steps': [
        'Open drawer menu',
        'Tap Exchange Rate Info',
        'Select currency pair',
        'View 7 or 30 day chart',
      ],
    },
    {
      'icon': Icons.person_outline,
      'title': 'Profile & Settings',
      'description':
      'Update your name, phone, country. Set default currency preference. Change password or delete account.',
      'color': const Color(0xFF607D8B),
      'steps': [
        'Open drawer menu',
        'Tap My Profile',
        'Update your information',
        'Set default currency',
      ],
    },
  ];

  List<Map<String, String>> get _filteredFaqs {
    if (_searchQuery.isEmpty) return _faqs;
    return _faqs.where((faq) {
      return faq['question']!
          .toLowerCase()
          .contains(_searchQuery.toLowerCase()) ||
          faq['answer']!
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
    }).toList();
  }











  Future<void> _launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@currensee.com',
      queryParameters: {
        'subject': 'CurrenSee Support Request',
      },
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No email app found. Please install one.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open email app: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }





  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        elevation: 0,
        title: const Text(
          'Help Center',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            color: const Color(0xFF1A73E8),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextFormField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              onChanged: (value) =>
                  setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search FAQs...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.white.withOpacity(0.8),
                  size: 20,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(
                    Icons.clear,
                    color: Colors.white70,
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.white.withOpacity(0.15),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.white,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── User Guides ──────────────────────
                  if (_searchQuery.isEmpty) ...[

                    _buildSectionTitle(
                      'User Guides',
                      Icons.menu_book_outlined,
                    ),
                    const SizedBox(height: 12),

                    // Horizontally scrollable guide cards
                    // SizedBox(
                    //   height: 190,
                    //   child: ListView.builder(
                    //     scrollDirection: Axis.horizontal,
                    //     itemCount: _guides.length,
                    //     itemBuilder: (context, index) {
                    //       return _buildGuideCard(
                    //         _guides[index],
                    //         index,
                    //       );
                    //     },
                    //   ),
                    // ),
// ── Horizontally scrollable guide cards with arrows ──
                    Stack(
                      children: [
                        SizedBox(
                          height: 190,
                          child: ListView.builder(
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            itemCount: _guides.length,
                            itemBuilder: (context, index) {
                              return _buildGuideCard(context, _guides[index], index);
                            },
                          ),
                        ),

                        // Left arrow
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: GestureDetector(
                              onTap: () {
                                _scrollController.animateTo(
                                  _scrollController.offset - 200,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(context).shadowColor.withOpacity(0.05),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.chevron_left,
                                  color: Color(0xFF1A73E8),
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Right arrow
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: GestureDetector(
                              onTap: () {
                                _scrollController.animateTo(
                                  _scrollController.offset + 200,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(context).shadowColor.withOpacity(0.05),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.chevron_right,
                                  color: Color(0xFF1A73E8),
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),



                    const SizedBox(height: 24),

                    // ── Quick Tips ─────────────────────
                    _buildSectionTitle(
                      'Quick Tips',
                      Icons.lightbulb_outline,
                    ),
                    const SizedBox(height: 12),
                    _buildQuickTips(context),

                    const SizedBox(height: 24),
                  ],

                  // ── FAQs ─────────────────────────────
                  _buildSectionTitle(
                    _searchQuery.isEmpty
                        ? 'Frequently Asked Questions'
                        : 'Search Results (${_filteredFaqs.length})',
                    Icons.quiz_outlined,
                  ),
                  const SizedBox(height: 12),

                  if (_filteredFaqs.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48,
                            color: Colors.grey.withOpacity(0.4),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No results found',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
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
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredFaqs.length,
                        itemBuilder: (context, index) {
                          return _buildFaqItem(
                            context,
                            _filteredFaqs[index],
                            index,
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),

                  // ── Contact Support ──────────────────
                  if (_searchQuery.isEmpty) ...[
                    _buildSectionTitle(
                      'Contact Support',
                      Icons.support_agent_outlined,
                    ),
                    const SizedBox(height: 12),

                    _buildContactCard(
                      context,
                      icon: Icons.email_outlined,
                      title: 'Email Support',
                      subtitle: 'support@currensee.com',
                      color: const Color(0xFF1A73E8),
                      onTap: _launchEmail,
                    ),

                    const SizedBox(height: 10),

                    // Response time
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A73E8).withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF1A73E8).withOpacity(0.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: Color(0xFF1A73E8),
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Response Time',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'We typically respond within 24-48 hours.',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Version info
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            'CurrenSee',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1A73E8),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Version 1.0.0',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Quick tips ────────────────────────────────────────
  Widget _buildQuickTips(BuildContext context) {
    final tips = [
      {
        'icon': Icons.swap_horiz,
        'tip': 'Swap currencies instantly using the ⇅ button in the converter.',
        'color': const Color(0xFF1A73E8),
      },
      {
        'icon': Icons.touch_app_outlined,
        'tip': 'No need to press Convert — just type and result appears instantly.',
        'color': const Color(0xFF34A853),
      },
      {
        'icon': Icons.refresh,
        'tip': 'Pull down on the News tab to refresh and get latest articles.',
        'color': const Color(0xFFEA4335),
      },
      {
        'icon': Icons.star_outline,
        'tip': 'Set a default currency in Profile to save time every conversion.',
        'color': const Color(0xFFFBBC04),
      },
    ];

    return Column(
      children: tips.map((tip) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (tip['color'] as Color).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  tip['icon'] as IconData,
                  color: tip['color'] as Color,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tip['tip'] as String,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ── Section title ─────────────────────────────────────
  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1A73E8), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ── Guide card ────────────────────────────────────────
  Widget _buildGuideCard(BuildContext context, Map<String, dynamic> guide, int index) {
    return GestureDetector(
      onTap: () => _showGuideDetails(guide),
      child: Container(
        width: 175,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: (guide['color'] as Color).withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (guide['color'] as Color).withOpacity(0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Icon + number
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  guide['icon'] as IconData,
                  color: guide['color'] as Color,
                  size: 28,
                ),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: (guide['color'] as Color).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: guide['color'] as Color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              guide['title'] as String,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: guide['color'] as Color,
              ),
            ),

            const SizedBox(height: 6),

            Expanded(
              child: Text(
                guide['description'] as String,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                  height: 1.4,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            const SizedBox(height: 8),

            // Tap to read more
            Row(
              children: [
                Text(
                  'Tap to read more',
                  style: TextStyle(
                    color: (guide['color'] as Color),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.arrow_forward_ios,
                  color: guide['color'] as Color,
                  size: 9,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Guide details bottom sheet ────────────────────────
  void _showGuideDetails(Map<String, dynamic> guide) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true, // ← add this
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SingleChildScrollView( // ← add this
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Icon + title
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (guide['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        guide['icon'] as IconData,
                        color: guide['color'] as Color,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      guide['title'] as String,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  guide['description'] as String,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Steps:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 12),

                // Steps
                ...(guide['steps'] as List<String>)
                    .asMap()
                    .entries
                    .map((e) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: (guide['color'] as Color).withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${e.key + 1}',
                              style: TextStyle(
                                color: guide['color'] as Color,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e.value,
                            style: const TextStyle(
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── FAQ item ──────────────────────────────────────────
  Widget _buildFaqItem(BuildContext context, Map<String, String> faq, int index) {
    final isExpanded = _expandedIndex == index;
    final isLast = index == _filteredFaqs.length - 1;

    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              _expandedIndex = isExpanded ? null : index;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A73E8).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Color(0xFF1A73E8),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    faq['question']!,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: isExpanded
                          ? const Color(0xFF1A73E8)
                          : null,
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: const Color(0xFF1A73E8),
                  size: 20,
                ),
              ],
            ),
          ),
        ),

        if (isExpanded)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8).withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              faq['answer']!,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),

        if (!isLast)
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: Theme.of(context).dividerColor,
          ),
      ],
    );
  }

  // ── Contact card ──────────────────────────────────────
  Widget _buildContactCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey[400],
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
