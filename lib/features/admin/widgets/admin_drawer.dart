import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';

class AdminDrawer extends StatelessWidget {
  final String currentRoute;

  const AdminDrawer({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [

          // ── Header ────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
            decoration: const BoxDecoration(
              color: Color(0xFF1A73E8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Admin Panel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'CurrenSee Management',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ── Navigation items ───────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [

                _buildNavItem(
                  context,
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  route: AppRoutes.adminDashboard,
                ),
                _buildNavItem(
                  context,
                  icon: Icons.people_outline,
                  label: 'Users',
                  route: AppRoutes.adminUsers,
                ),
                _buildNavItem(
                  context,
                  icon: Icons.currency_exchange,
                  label: 'Conversions',
                  route: AppRoutes.adminConversions,
                ),
                _buildNavItem(
                  context,
                  icon: Icons.notifications_outlined,
                  label: 'Rate Alerts',
                  route: AppRoutes.adminAlerts,
                ),
                _buildNavItem(
                  context,
                  icon: Icons.rate_review_outlined,
                  label: 'Feedback',
                  route: AppRoutes.adminFeedback,
                ),

                const Divider(height: 32),

                // ── Back to app ────────────────────
                _buildNavItem(
                  context,
                  icon: Icons.arrow_back,
                  label: 'Back to App',
                  route: AppRoutes.home,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Nav item ──────────────────────────────────────────
  Widget _buildNavItem(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String route,
        Color color = const Color(0xFF1A73E8),
      }) {
    final isActive = currentRoute == route;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFF1A73E8).withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isActive
            ? Border.all(
          color: const Color(0xFF1A73E8).withOpacity(0.3),
          width: 1,
        )
            : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? const Color(0xFF1A73E8) : color,
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF1A73E8) : null,
            fontWeight:
            isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        onTap: () {
          Navigator.pop(context); // close drawer
          if (currentRoute != route) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              route,
                  (r) => false,
            );
          }
        },
      ),
    );
  }
}