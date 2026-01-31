import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../coop_center/coop_center_screen.dart';
import '../widgets/bottom_nav_bar.dart';
import '../../../providers/data_providers.dart';
import '../../wallet/presentation/screens/send_money_screen.dart';
import '../../wallet/presentation/screens/wallet_screen.dart';
import 'edit_profile_screen.dart';
import 'qr_code_screen.dart';
import '../../inbox/screens/inbox_screen.dart';
import '../../qr_scanner/screens/qr_scanner_screen.dart';
import '../../farm/farm_management_screen.dart';
import '../../reports/reports_dashboard_screen.dart';
import '../../id_station/id_station_screen.dart';
// import '../../loan/loan_list_screen.dart'; // Removed as requested to replace Loans with QR

class MemberDashboardScreen extends ConsumerStatefulWidget {
  const MemberDashboardScreen({super.key});

  @override
  ConsumerState<MemberDashboardScreen> createState() =>
      _MemberDashboardScreenState();
}

class _MemberDashboardScreenState extends ConsumerState<MemberDashboardScreen> {
  Map<String, dynamic>? _memberData;
  List<Map<String, dynamic>> _lands = [];
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = true;
  int _currentIndex = 0;
  late PageController _pageController;

  final ScrollController _txScrollController = ScrollController();
  int _txPage = 0;
  bool _isLoadingMoreTx = false;
  bool _hasMoreTx = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadMemberData();
    _txScrollController.addListener(_onTxScroll);
  }

  void _onTxScroll() {
    if (_txScrollController.position.pixels >=
            _txScrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMoreTx &&
        _hasMoreTx) {
      _fetchMoreTransactions();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadMemberData() async {
    try {
      final repository = ref.read(memberDashboardRepositoryProvider);

      // Load Profile
      final memberResponse = await repository.getCurrentMemberProfile();

      // Load Lands
      final landsResponse = await repository.getMemberLands();

      // Load first page of Transactions
      _txPage = 0;
      final transactionsResponse = await repository.getMemberTransactions(
        page: _txPage,
      );

      if (mounted) {
        setState(() {
          _memberData = memberResponse;
          _lands = landsResponse;
          _transactions = transactionsResponse;
          _hasMoreTx = transactionsResponse.length == 20;
          _txPage++;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading member data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchMoreTransactions() async {
    if (_isLoadingMoreTx || !_hasMoreTx) return;

    setState(() => _isLoadingMoreTx = true);

    try {
      final repository = ref.read(memberDashboardRepositoryProvider);
      final newTransactions = await repository.getMemberTransactions(
        page: _txPage,
      );

      if (mounted) {
        setState(() {
          _transactions.addAll(newTransactions);
          _hasMoreTx = newTransactions.length == 20;
          _txPage++;
          _isLoadingMoreTx = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching more transactions: $e');
      if (mounted) {
        setState(() => _isLoadingMoreTx = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Default to some data if loading fails or member not found (for demo purposes)
    // In production we should handle this gracefully
    final member =
        _memberData ??
        {
          'name': 'Demo Member',
          'role': 'Rice Farmer',
          'id': 'M-2024-001',
          'wallet_balance': 0.0,
          'savings_balance': 0.0,
        };

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Slate 100
      body: Row(
        children: [
          // Sidebar (Desktop)
          if (MediaQuery.of(context).size.width > 900) _buildSidebar(context),

          // Main Content with PageView
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              children: [
                // Page 0: Home Dashboard
                _buildHomePage(member),

                // Page 1: Inbox
                _buildInboxPage(member),

                // Page 2: QR Code
                _buildQRCodePage(member),

                // Page 3: Transactions
                _buildTransactionsPage(member),

                // Page 4: Profile
                _buildProfilePage(member),
              ],
            ),
          ),
        ],
      ),
      drawer: MediaQuery.of(context).size.width <= 900
          ? Drawer(child: _buildSidebar(context))
          : null,
      appBar: MediaQuery.of(context).size.width <= 900
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black),
              title: Text(
                _getPageTitle(),
                style: GoogleFonts.inter(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      // Bottom Navigation (Mobile/Tablet only)
      bottomNavigationBar: MediaQuery.of(context).size.width <= 900
          ? StreamBuilder<int>(
              stream: ref.read(inboxRepositoryProvider).getUnreadCountStream(),
              builder: (context, snapshot) {
                return MemberBottomNavBar(
                  currentIndex: _currentIndex,
                  unreadCount: snapshot.data ?? 0,
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                );
              },
            )
          : null,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const QRScannerScreen()),
          );
        },
        backgroundColor: const Color(0xFF10B981),
        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
        label: Text(
          'Scan QR',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Helper method to get page title based on current index
  String _getPageTitle() {
    switch (_currentIndex) {
      case 0:
        return 'My Portal';
      case 1:
        return 'Inbox';
      case 2:
        return 'QR Code';
      case 3:
        return 'Transactions';
      case 4:
        return 'Profile';
      default:
        return 'My Portal';
    }
  }

  // Page 0: Home Dashboard
  Widget _buildHomePage(Map<String, dynamic> member) {
    return RefreshIndicator(
      onRefresh: _loadMemberData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Portal',
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Rice Farmer Dashboard',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white,
                  backgroundImage: member['profile_image'] != null
                      ? NetworkImage(member['profile_image'])
                      : null,
                  child: member['profile_image'] == null
                      ? const Icon(Icons.person, color: Colors.grey)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Dashboard Content
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          children: [
                            _buildDigitalIdCard(member),
                            const SizedBox(height: 24),
                            _buildLandCard(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 6,
                        child: Column(
                          children: [
                            _buildFinancialCard(member),
                            const SizedBox(height: 24),
                            _buildProfileCard(member),
                            const SizedBox(height: 24),
                            _buildTransactionsCard(),
                          ],
                        ),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildDigitalIdCard(member),
                      const SizedBox(height: 24),
                      _buildFinancialCard(member),
                      const SizedBox(height: 24),
                      _buildServicesGrid(context),
                      const SizedBox(height: 32),
                      _buildExploreSection(context),
                      const SizedBox(height: 32),
                      _buildProfileCard(member),
                      const SizedBox(height: 24),
                      _buildLandCard(),
                      const SizedBox(height: 24),
                      _buildTransactionsCard(),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // Page 1: Inbox
  Widget _buildInboxPage(Map<String, dynamic> member) {
    // Import the InboxScreen from the inbox feature
    return const InboxScreen();
  }

  // Page 2: QR Code
  Widget _buildQRCodePage(Map<String, dynamic> member) {
    return QRCodeScreen(memberData: member);
  }

  Widget _buildTransactionsPage(Map<String, dynamic> member) {
    if (_transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'No transaction history found',
              style: GoogleFonts.inter(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMemberData,
      child: ListView.builder(
        controller: _txScrollController,
        padding: const EdgeInsets.all(24),
        itemCount: _transactions.length + (_hasMoreTx ? 1 : 0) + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                'Transaction History',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
            );
          }

          if (index == _transactions.length + 1) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final tx = _transactions[index - 1];
          final type = tx['type'] as String? ?? 'UNKNOWN';
          final amount = (tx['amount'] as num?)?.toDouble() ?? 0.0;
          final isPositive =
              type == 'CASH_IN' || type == 'SUBSIDY' || type == 'EARNINGS';
          final currencyFormat = NumberFormat.currency(
            locale: 'en_PH',
            symbol: '₱',
          );

          IconData icon;
          switch (type) {
            case 'CASH_IN':
              icon = Icons.add_circle_outline;
            case 'CASH_OUT':
              icon = Icons.remove_circle_outline;
            case 'LOAN_PAYMENT':
              icon = Icons.payment;
            case 'SHARE_CAPITAL_ADD':
              icon = Icons.account_balance_wallet;
            default:
              icon = Icons.receipt_long;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (isPositive ? Colors.green : Colors.blue).withValues(
                      alpha: 0.1,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: isPositive ? Colors.green : Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type.replaceAll('_', ' '),
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        DateFormat(
                          'MMM dd, yyyy • hh:mm a',
                        ).format(DateTime.parse(tx['created_at'])),
                        style: GoogleFonts.inter(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${isPositive ? '+ ' : '- '}${currencyFormat.format(amount)}',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: isPositive ? Colors.green : Colors.red,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Page 4: Profile
  Widget _buildProfilePage(Map<String, dynamic> member) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Profile',
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 24),
          _buildProfileCard(member),
          const SizedBox(height: 32),
          Text(
            'My Registered Lands',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          if (_lands.isEmpty)
            _buildLandCard() // Shows the "empty" state card
          else
            ..._lands.map(
              (land) => Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: _buildLandCardForList(land),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLandCardForList(Map<String, dynamic> land) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                land['name'] ?? 'Untitled Land',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Icon(Icons.landscape, color: Color(0xFF10B981)),
            ],
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Size', '${land['size_hectares'] ?? 0} Hectares'),
          _buildDetailRow('Location', land['location'] ?? 'N/A'),
          _buildDetailRow('Crop Type', land['crop_type'] ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 260,
      color: const Color(0xFF0F172A), // Slate 900
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo Area
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CoopLink',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    'BPACO',
                    style: GoogleFonts.inter(
                      color: const Color(0xFF94A3B8), // Slate 400
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 48),

          // Menu
          _buildMenuItem(Icons.dashboard, 'My Portal', isActive: true),
          _buildMenuItem(
            Icons.hub,
            'Coordination Center',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CoopCenterScreen()),
              );
            },
          ),

          const Spacer(),
          const Divider(color: Color(0xFF334155)),
          _buildMenuItem(
            Icons.logout,
            'Log Out',
            color: Colors.redAccent,
            onTap: () async {
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String label, {
    bool isActive = false,
    Color? color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: isActive
            ? BoxDecoration(
                color: const Color(0xFF1E293B), // Slate 800
                borderRadius: BorderRadius.circular(12),
                border: const Border(
                  left: BorderSide(color: Color(0xFF10B981), width: 4),
                ),
              )
            : null,
        child: Row(
          children: [
            Icon(
              icon,
              color:
                  color ?? (isActive ? Colors.white : const Color(0xFF94A3B8)),
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                color:
                    color ??
                    (isActive ? Colors.white : const Color(0xFF94A3B8)),
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDigitalIdCard(Map<String, dynamic> member) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF334155),
          ], // Slate 900 to Slate 700
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background Pattern (Placeholder)
          Positioned(
            right: -20,
            top: -20,
            child: Opacity(
              opacity: 0.05,
              child: Image.asset(
                'assets/logo/coop_logo.png',
                width: 300,
                height: 300,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BPACO MEMBER',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF94A3B8),
                            fontSize: 12,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Full Access',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF10B981),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Active',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF10B981),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withValues(alpha: 0.3),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      backgroundImage: member['profile_image'] != null
                          ? NetworkImage(member['profile_image'])
                          : null,
                      child: member['profile_image'] == null
                          ? const Icon(
                              Icons.person,
                              color: Colors.grey,
                              size: 40,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Column(
                    children: [
                      Text(
                        member['name'] ?? 'Unknown Member',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        member['role'] ?? 'Rice Farmer',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        color: Colors.black, // Placeholder for QR
                        child: const Icon(Icons.qr_code, color: Colors.white),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ID: ${member['id']}',
                              style: GoogleFonts.robotoMono(
                                color: const Color(0xFF0F172A),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Scan for verification',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF64748B),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialCard(Map<String, dynamic> member) {
    final currencyFormat = NumberFormat.currency(locale: 'en_PH', symbol: '₱');
    final balance = (member['wallet_balance'] as num?)?.toDouble() ?? 0.0;
    final savings = (member['savings_balance'] as num?)?.toDouble() ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B), // Dark Emerald / Green
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: NetworkImage(
            'https://www.transparenttextures.com/patterns/cubes.png',
          ), // Subtle pattern if we had one
          opacity: 0.1,
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Funds',
                style: GoogleFonts.inter(
                  color: const Color(0xFF6EE7B7), // Emerald 300
                  fontSize: 14,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Savings: ${currencyFormat.format(savings)}',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            currencyFormat.format(balance),
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesGrid(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 20,
        crossAxisSpacing: 0,
        children: [
          _buildServiceItem(
            context,
            Icons.send_rounded,
            'Send',
            const Color(0xFF3B82F6), // Blue 500
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SendMoneyScreen(),
                ),
              ).then((_) {
                if (_memberData != null) _loadMemberData();
              });
            },
          ),
          _buildServiceItem(
            context,
            Icons.qr_code_rounded,
            'QR',
            const Color(0xFF6366F1), // Indigo 500
            onTap: () {
              if (_memberData != null) {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (context) => Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(
                          'QR Services',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF6366F1,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.qr_code_rounded,
                              color: Color(0xFF6366F1),
                            ),
                          ),
                          title: Text(
                            'My QR Code',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Show your QR for verification',
                            style: GoogleFonts.inter(fontSize: 12),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    QRCodeScreen(memberData: _memberData!),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.qr_code_scanner_rounded,
                              color: Color(0xFF10B981),
                            ),
                          ),
                          title: Text(
                            'Scan QR',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Scan barcodes or other members',
                            style: GoogleFonts.inter(fontSize: 12),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const QRScannerScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                );
              }
            },
          ),
          _buildServiceItem(
            context,
            Icons.account_balance_wallet_rounded,
            'Wallet',
            const Color(0xFFF59E0B), // Amber 500
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WalletScreen()),
              );
            },
          ),
          _buildServiceItem(
            context,
            Icons.receipt_long_rounded,
            'Bills',
            const Color(0xFFEF4444), // Red 500
          ),
          _buildServiceItem(
            context,
            Icons.bar_chart_rounded,
            'Reports',
            const Color(0xFF8B5CF6), // Violet 500
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ReportsDashboardScreen(),
                ),
              );
            },
          ),
          _buildServiceItem(
            context,
            Icons.badge_rounded,
            'IDs',
            const Color(0xFF6366F1), // Indigo 500
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IDStationScreen()),
              );
            },
          ),
          _buildServiceItem(
            context,
            Icons.qr_code_scanner_rounded,
            'Scan Pay',
            const Color(0xFF06B6D4), // Cyan 500
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QRScannerScreen()),
              );
            },
          ),
          _buildServiceItem(
            context,
            Icons.agriculture_rounded,
            'Farm Mgmt',
            const Color(0xFF15803D), // Green 700
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FarmManagementScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceItem(
    BuildContext context,
    IconData icon,
    String label,
    Color color, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E293B),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildExploreSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Explore the App',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Row(
                  children: [
                    Text(
                      'View All',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF3B82F6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildExploreItem(Icons.security, 'Insurance', Colors.blue),
              _buildExploreItem(Icons.card_giftcard, 'Rewards', Colors.orange),
              _buildExploreItem(Icons.restaurant, 'Food Hub', Colors.red),
              _buildExploreItem(Icons.flight, 'Travel', Colors.indigo),
              _buildExploreItem(Icons.eco, 'GForest', Colors.green),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExploreItem(IconData icon, String label, Color color) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(Map<String, dynamic> member) {
    final bio =
        member['bio'] ??
        'Dedicated member of the cooperative focusing on sustainable rice farming.';
    // Parse skills from various formats (List, String, etc.)
    final skillsRaw = member['skills'];
    List<String> skills = [];
    if (skillsRaw is List) {
      skills = skillsRaw.map((e) => e.toString()).toList();
    } else if (skillsRaw is String) {
      skills = skillsRaw.split(',').map((e) => e.trim()).toList();
    } else {
      skills = ['Farming', 'Harvesting'];
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)), // Slate 200
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Profile',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Color(0xFF10B981)),
                onPressed: () {
                  if (_memberData != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            EditProfileScreen(memberData: _memberData!),
                      ),
                    ).then((success) {
                      if (success == true) {
                        _loadMemberData();
                      }
                    });
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            bio,
            style: GoogleFonts.inter(
              color: const Color(0xFF64748B),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Skills & Expertise',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills
                .map(
                  (skill) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      skill,
                      style: GoogleFonts.inter(
                        color: const Color(0xFF475569),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLandCard() {
    if (_lands.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.landscape_outlined,
                size: 48,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text(
                'No lands registered yet',
                style: GoogleFonts.inter(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    final land = _lands.first;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Registered Land',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Icon(
                Icons.landscape,
                color: const Color(0xFF10B981).withValues(alpha: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildDetailRow('Farm Name', land['name'] ?? 'N/A'),
          const Divider(height: 24),
          _buildDetailRow('Size', '${land['size_hectares'] ?? 0} Hectares'),
          const Divider(height: 24),
          _buildDetailRow('Location', land['location'] ?? 'N/A'),
          const Divider(height: 24),
          _buildDetailRow('Crop Type', land['crop_type'] ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: const Color(0xFF64748B),
            fontSize: 13,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.inter(
              color: color ?? const Color(0xFF0F172A),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Transactions',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() => _currentIndex = 3);
                  _pageController.animateToPage(
                    3,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                child: Text(
                  'View All',
                  style: GoogleFonts.inter(color: const Color(0xFF10B981)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_transactions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'No recent transactions',
                  style: GoogleFonts.inter(color: Colors.grey),
                ),
              ),
            )
          else
            ..._transactions.take(3).map((tx) {
              final type = tx['type'] as String? ?? 'UNKNOWN';
              final amount = (tx['amount'] as num?)?.toDouble() ?? 0.0;
              final isPositive =
                  type == 'CASH_IN' || type == 'SUBSIDY' || type == 'EARNINGS';
              final currencyFormat = NumberFormat.currency(
                locale: 'en_PH',
                symbol: '₱',
              );

              IconData icon;
              switch (type) {
                case 'CASH_IN':
                  icon = Icons.add_circle_outline;
                case 'CASH_OUT':
                  icon = Icons.remove_circle_outline;
                case 'LOAN_PAYMENT':
                  icon = Icons.payment;
                case 'SHARE_CAPITAL_ADD':
                  icon = Icons.account_balance_wallet;
                default:
                  icon = Icons.receipt_long;
              }

              return _buildTransactionItem(
                icon,
                type.replaceAll('_', ' '),
                tx['description'] ?? 'No description',
                '${isPositive ? '+ ' : '- '}${currencyFormat.format(amount)}',
                isPositive,
              );
            }),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(
    IconData icon,
    String title,
    String subtitle,
    String amount,
    bool isPositive,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF475569), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              color: isPositive
                  ? const Color(0xFF10B981)
                  : const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}
