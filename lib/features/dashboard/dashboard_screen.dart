import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../member/member_list_screen.dart';
import '../loan/loan_list_screen.dart';
import '../coop_center/coop_center_screen.dart';
import '../reports/reports_dashboard_screen.dart';
import '../farm/farm_management_screen.dart';
import '../id_station/id_station_screen.dart';
import '../auth/services/auth_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6), // Gray 100
      body: Row(
        children: [
          // Sidebar (Desktop/Tablet) - Hidden on mobile, can be added to drawer
          if (MediaQuery.of(context).size.width > 800) _buildSidebar(context),

          // Main Content
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 120,
                  floating: true,
                  pinned: true,
                  backgroundColor: Colors.white,
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'Cooperative Overview',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    centerTitle: false,
                    titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                  ),
                  actions: [
                    // System Status
                    Container(
                      margin: const EdgeInsets.only(right: 16, top: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber[100]!),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.local_activity,
                            color: Colors.amber,
                            size: 16,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'System Online',
                            style: TextStyle(
                              color: Colors.amber,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Welcome Text
                      const Text(
                        'Welcome back, Administrator. Here\'s what\'s happening today.',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      const SizedBox(height: 24),

                      // Stats Grid
                      _buildStatsGrid(currencyFormat),
                      const SizedBox(height: 32),

                      // Main Charts & Quick Actions
                      _buildMainContent(context),

                      const SizedBox(height: 32),
                      const Text(
                        'Recent Activity',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildRecentActivity(),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: MediaQuery.of(context).size.width <= 800
          ? Drawer(child: _buildSidebar(context))
          : null,
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 250,
      color: const Color(0xFF111827), // Zinc 900
      child: Column(
        children: [
          const SizedBox(height: 32),
          // Logo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.asset(
                      'assets/logo/coop_logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CoopLink',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'BPACO',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // Navigation Items
          _buildNavItem(
            context,
            Icons.dashboard,
            'Dashboard',
            isActive: true,
            onTap: () {},
          ),
          _buildNavItem(
            context,
            Icons.people,
            'Member Registry',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MemberListScreen()),
            ),
          ),
          _buildNavItem(
            context,
            Icons.track_changes,
            'Coordination Center',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CoopCenterScreen()),
            ),
          ),
          _buildNavItem(
            context,
            Icons.credit_card,
            'ID Station',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const IDStationScreen()),
            ),
          ),
          _buildNavItem(
            context,
            Icons.map,
            'Farm Management',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FarmManagementScreen()),
            ),
          ),
          _buildNavItem(
            context,
            Icons.monetization_on,
            'Loan Management',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoanListScreen()),
            ),
          ),
          _buildNavItem(
            context,
            Icons.analytics,
            'Reports',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportsDashboardScreen()),
            ),
          ),

          const Spacer(),
          const Divider(color: Colors.white24),
          _buildNavItem(
            context,
            Icons.logout,
            'Log Out',
            color: Colors.red[200],
            onTap: () async {
              await AuthService().signOut();
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label, {
    bool isActive = false,
    Color? color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: isActive
            ? const BoxDecoration(
                color: Color(0xFF1F2937),
                border: Border(
                  right: BorderSide(color: Colors.green, width: 3),
                ),
              )
            : null,
        child: Row(
          children: [
            Icon(
              icon,
              color: color ?? (isActive ? Colors.white : Colors.grey),
              size: 20,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: color ?? (isActive ? Colors.white : Colors.grey),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(NumberFormat currencyFormat) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth < 600 ? 1 : 3;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.2, // wide cards
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildStatCard('Total Members', '1,245', Icons.people, Colors.blue),
            _buildStatCard(
              'Active Members',
              '982',
              Icons.how_to_reg,
              Colors.green,
            ),
            _buildStatCard(
              'Total Funds',
              currencyFormat.format(12500000),
              Icons.account_balance_wallet,
              Colors.purple,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    MaterialColor color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color[700]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 1000;

    final chartSection = Container(
      height: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Financial Growth',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: Container(
              color: Colors.grey[50],
              child: const Center(
                child: Text(
                  'Financial Chart Placeholder',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final quickActions = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildActionButton(
            context,
            'Register New Member',
            Icons.person_add,
            Colors.green,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MemberListScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            context,
            'Generate Weekly Report',
            Icons.file_copy,
            Colors.blue,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ReportsDashboardScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            context,
            'Issue ID Card',
            Icons.badge,
            Colors.orange,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IDStationScreen()),
              );
            },
          ),
        ],
      ),
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: chartSection),
          const SizedBox(width: 24),
          Expanded(flex: 1, child: quickActions),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [chartSection, const SizedBox(height: 24), quickActions],
      );
    }
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    MaterialColor color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color[50],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(icon, color: color[700], size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: color[900],
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color[300]),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        children: [
          _buildActivityItem(
            'Cash In',
            '+ PHP 5,000.00',
            'Today, 10:23 AM',
            true,
          ),
          const Divider(),
          _buildActivityItem(
            'Loan Payment',
            '- PHP 1,200.00',
            'Yesterday, 2:15 PM',
            false,
          ),
          const Divider(),
          _buildActivityItem(
            'Cash In',
            '+ PHP 500.00',
            'Yesterday, 9:00 AM',
            true,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
    String label,
    String amount,
    String date,
    bool isPositive,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isPositive ? Colors.green : Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        date,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isPositive ? Colors.green[600] : Colors.red[600],
            ),
          ),
        ],
      ),
    );
  }
}
