import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bpaco_coop_one/features/user/user_screen.dart';
import 'package:intl/intl.dart';
import '../member/member_list_screen.dart';
import '../loan/loan_list_screen.dart';
import '../coop_center/coop_center_screen.dart';
import '../reports/reports_dashboard_screen.dart';
import '../farm/farm_management_screen.dart';
import '../id_station/id_station_screen.dart';
import '../../providers/data_providers.dart';
import '../../logic/version_check_service.dart';
import '../legal/privacy_policy_screen.dart';
import '../legal/terms_of_service_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  String? _error;
  int _currentIndex = 0;
  VersionStatus _versionStatus = VersionStatus.upToDate;
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
    _checkAppVersion();
  }

  Future<void> _checkAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final status = await ref.read(versionCheckServiceProvider).checkVersion();
    if (mounted) {
      setState(() {
        _appVersion = packageInfo.version;
        _versionStatus = status;
      });
    }
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repository = ref.read(dashboardRepositoryProvider);
      final stats = await repository.getDashboardStats();
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_PH', symbol: '₱');
    final userId =
        ref.read(authRepositoryProvider).currentSession?.user.id ?? '';
    final userRoleAsync = ref.watch(userRoleProvider(userId));
    final isAdmin = userRoleAsync.maybeWhen(
      data: (user) =>
          user?['role'] == 'ADMIN' || user?['role'] == 'SUPER_ADMIN',
      orElse: () => false,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      drawer: isAdmin && MediaQuery.of(context).size.width <= 800
          ? Drawer(child: _buildSidebar(context))
          : null,
      body: Row(
        children: [
          if (MediaQuery.of(context).size.width > 800) _buildSidebar(context),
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
                      'BPACO APP',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    centerTitle: false,
                    titlePadding: EdgeInsets.only(
                      left: isAdmin && MediaQuery.of(context).size.width <= 800
                          ? 56
                          : 20,
                      bottom: 16,
                    ),
                  ),
                  actions: [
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
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_activity,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _versionStatus == VersionStatus.updateRequired
                                ? 'Update Required'
                                : 'System Online',
                            style: const TextStyle(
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
                if (_versionStatus != VersionStatus.upToDate &&
                    _versionStatus != VersionStatus.error)
                  SliverToBoxAdapter(child: _buildUpdateBanner()),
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
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _error != null
                          ? Center(
                              child: Column(
                                children: [
                                  Text(
                                    'Error: $_error',
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: _loadStats,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          : _buildStatsGrid(currencyFormat),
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
                      const SizedBox(height: 32),
                      if (_appVersion.isNotEmpty)
                        Center(
                          child: Text(
                            'Version $_appVersion',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width <= 800
          ? BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
                // Handle navigation based on index
                switch (index) {
                  case 0:
                    // Currently on Home, maybe refresh?
                    _loadStats();
                    break;
                  case 1:
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MemberListScreen(),
                      ),
                    );
                    break;
                  case 2:
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoanListScreen()),
                    );
                    break;
                  case 3:
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReportsDashboardScreen(),
                      ),
                    );
                    break;
                  case 4:
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UserManagementScreen(),
                      ),
                    );
                    break;
                }
              },
              type: BottomNavigationBarType.fixed,
              selectedItemColor: const Color(0xFF004D20), // Heritage Green
              unselectedItemColor: Colors.grey,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.people),
                  label: 'Members',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.monetization_on),
                  label: 'Loans',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.analytics),
                  label: 'Reports',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'User',
                ),
              ],
            )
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
                  width: 64,
                  height: 64,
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CoopLink',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'BPACO',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),

          // Navigation Items
          _buildNavItem(
            context,
            Icons.dashboard,
            'Home',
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
          // New User module navigation item
          _buildNavItem(
            context,
            Icons.person,
            'User',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UserManagementScreen()),
            ),
          ),

          const Spacer(),
          const Divider(color: Colors.white24),
          _buildNavItem(
            context,
            Icons.privacy_tip_outlined,
            'Privacy Policy',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
            ),
          ),
          _buildNavItem(
            context,
            Icons.description_outlined,
            'Terms of Service',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()),
            ),
          ),
          const Divider(color: Colors.white24),
          _buildNavItem(
            context,
            Icons.logout,
            'Log Out',
            color: Colors.red[200],
            onTap: () async {
              await ref.read(authRepositoryProvider).signOut();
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
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color ?? (isActive ? Colors.white : Colors.grey),
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(NumberFormat currencyFormat) {
    if (_stats == null) {
      return const SizedBox.shrink();
    }

    final totalMembers = _stats!['total_members']?.toString() ?? '0';
    final activeMembers = _stats!['active_members']?.toString() ?? '0';
    final totalLoans = _stats!['total_loans_amount'] ?? 0.0;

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
            _buildStatCard(
              'Total Members',
              totalMembers,
              Icons.people,
              Colors.blue,
            ),
            _buildStatCard(
              'Active Members',
              activeMembers,
              Icons.how_to_reg,
              Colors.green,
            ),
            _buildStatCard(
              'Total Loans',
              currencyFormat.format(totalLoans),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Cooperative Modules',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(onPressed: () {}, child: const Text('View All')),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.85,
            children: [
              _buildModuleIcon(
                context,
                'Members',
                Icons.people,
                Colors.blue,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MemberListScreen()),
                ),
              ),
              _buildModuleIcon(
                context,
                'Loans',
                Icons.monetization_on,
                Colors.green,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoanListScreen()),
                ),
              ),
              _buildModuleIcon(
                context,
                'Coop Hub',
                Icons.business_center,
                Colors.orange,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CoopCenterScreen()),
                ),
              ),
              _buildModuleIcon(
                context,
                'ID Station',
                Icons.badge,
                Colors.amber,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const IDStationScreen()),
                ),
              ),
              _buildModuleIcon(
                context,
                'Farm Mgmt',
                Icons.agriculture,
                Colors.teal,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FarmManagementScreen(),
                  ),
                ),
              ),
              _buildModuleIcon(
                context,
                'Reports',
                Icons.bar_chart,
                Colors.purple,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportsDashboardScreen(),
                  ),
                ),
              ),
              _buildModuleIcon(
                context,
                'Users',
                Icons.admin_panel_settings,
                Colors.indigo,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UserManagementScreen(),
                  ),
                ),
              ),
              _buildModuleIcon(
                context,
                'Settings',
                Icons.settings,
                Colors.grey,
                () {},
              ),
            ],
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

  Widget _buildModuleIcon(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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

  Widget _buildUpdateBanner() {
    final isRequired = _versionStatus == VersionStatus.updateRequired;
    return Container(
      width: double.infinity,
      color: isRequired ? Colors.red[100] : Colors.blue[100],
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          Icon(
            isRequired ? Icons.warning : Icons.info,
            color: isRequired ? Colors.red : Colors.blue,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              isRequired
                  ? 'A critical update is required to continue using the app.'
                  : 'A new version of CoopLink is available.',
              style: TextStyle(
                color: isRequired ? Colors.red[900] : Colors.blue[900],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              // TODO: Launch App Store / Play Store
            },
            child: Text(
              isRequired ? 'UPDATE NOW' : 'DETAILS',
              style: TextStyle(
                color: isRequired ? Colors.red : Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
