import 'package:flutter/material.dart';
import '../../../core/providers/theme_notifier.dart';
import '../../../core/routes/app_routes.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ── AppBar — always blue + white ──────────────────
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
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

                  // ── Account ───────────────────────────
                  _buildSectionTitle(context, 'Account'),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    context: context,
                    children: [
                      _buildSettingsTile(
                        context,
                        icon: Icons.person_outline,
                        iconColor: const Color(0xFF1A73E8),
                        title: 'My Profile',
                        subtitle: 'Update your personal information',
                        onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Notifications ─────────────────────
                  _buildSectionTitle(context, 'Notifications'),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    context: context,
                    children: [
                      _buildSettingsTile(
                        context,
                        icon: Icons.notifications_outlined,
                        iconColor: const Color(0xFFFBBC04),
                        title: 'Notification Preferences',
                        subtitle: 'Manage your notification settings',
                        onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
                      ),
                      _buildDivider(context),
                      _buildSettingsTile(
                        context,
                        icon: Icons.notifications_active_outlined,
                        iconColor: const Color(0xFFEA4335),
                        title: 'Rate Alerts',
                        subtitle: 'Set alerts for currency rates',
                        onTap: () => Navigator.pushNamed(context, AppRoutes.alerts),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── App ───────────────────────────────
                  _buildSectionTitle(context, 'App'),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    context: context,
                    children: [
                      _buildSettingsTile(
                        context,
                        icon: Icons.dark_mode_outlined,
                        iconColor: const Color(0xFF5C6BC0),
                        title: 'Dark Mode',
                        subtitle: 'Switch between light and dark theme',
                        onTap: () => Provider.of<ThemeNotifier>(context, listen: false).toggleTheme(),
                        trailing: Switch(
                          value: Provider.of<ThemeNotifier>(context).isDarkMode,
                          onChanged: (_) => Provider.of<ThemeNotifier>(context, listen: false).toggleTheme(),
                          activeColor: const Color(0xFF1A73E8),
                        ),
                      ),
                      _buildDivider(context),
                      _buildSettingsTile(
                        context,
                        icon: Icons.help_outline,
                        iconColor: const Color(0xFF9C27B0),
                        title: 'Help Center',
                        subtitle: 'FAQs, guides and support',
                        onTap: () => Navigator.pushNamed(context, AppRoutes.helpCenter),
                      ),
                      _buildDivider(context),
                      _buildSettingsTile(
                        context,
                        icon: Icons.rate_review_outlined,
                        iconColor: const Color(0xFF34A853),
                        title: 'Send Feedback',
                        subtitle: 'Rate the app and report issues',
                        onTap: () => Navigator.pushNamed(context, AppRoutes.feedback),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── About ─────────────────────────────
                  _buildSectionTitle(context, 'About'),
                  const SizedBox(height: 10),
                  _buildSettingsCard(
                    context: context,
                    children: [
                      _buildSettingsTile(
                        context,
                        icon: Icons.info_outline,
                        iconColor: const Color(0xFF607D8B),
                        title: 'App Version',
                        subtitle: 'Version 1.0.0',
                        onTap: () {},
                        showArrow: false,
                      ),
                      _buildDivider(context),
                      _buildSettingsTile(
                        context,
                        icon: Icons.security_outlined,
                        iconColor: const Color(0xFF00897B),
                        title: 'Privacy Policy',
                        subtitle: 'How we handle your data',
                        onTap: () {},
                      ),
                    ],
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
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7) ?? Colors.grey,
          letterSpacing: 1,
        ),
      ),
    );
  }

  // ── Settings card — blue border + blue shadow ─────────
  Widget _buildSettingsCard({
    required BuildContext context,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1A73E8).withOpacity(0.6), // ← blue border
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A73E8).withOpacity(0.06), // ← blue shadow
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // ── Settings tile ─────────────────────────────────────
  Widget _buildSettingsTile(
      BuildContext context, {
        required IconData icon,
        required Color iconColor,
        required String title,
        required String subtitle,
        required VoidCallback onTap,
        bool showArrow = true,
        Widget? trailing,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [

            // ── Colored icon circle ────────────────────
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),

            const SizedBox(width: 14),

            // ── Title + subtitle ───────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7) ?? Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // ── Trailing widget OR arrow ───────────────
            if (trailing != null)
              trailing
            else if (showArrow)
              Icon(
                Icons.arrow_forward_ios,
                color: Theme.of(context).iconTheme.color?.withOpacity(0.4),
                size: 14,
              ),
          ],
        ),
      ),
    );
  }

  // ── Divider ───────────────────────────────────────────
  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(context).dividerColor.withOpacity(0.15),
    );
  }
}