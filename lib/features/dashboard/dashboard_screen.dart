import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../member/member_list_screen.dart';
import '../loan/loan_list_screen.dart';
import '../coop_center/coop_center_screen.dart';
import '../reports/reports_dashboard_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Currency formatter for Philippine Peso
    final currencyFormat = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return Scaffold(
      backgroundColor: Colors.grey[100], // Light background for contrast
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            _buildHeader(context, currencyFormat),
            // Menu Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildMenuGrid(context),
            ),
            const SizedBox(height: 24),
            // Promos Section
            _buildSectionHeader('Promos for You', 'View All'),
            _buildPromoCard(),
            const SizedBox(height: 24),
            // Recent Activity
            _buildSectionHeader('Recent Activity', ''),
            const SizedBox(height: 100), // Spacing for scrolling
          ],
        ),
      ),
      // Bottom Navigation Bar placeholder to match typical wallet apps
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Activity'),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, NumberFormat currencyFormatter) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0052CC), // Deep Blue standard for finance apps
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () {},
              ),
              const Text(
                'Help',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'AVAILABLE BALANCE',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.visibility, color: Colors.white70, size: 14),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            currencyFormatter.format(15420.50),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          // Removed the overlapping card design that was causing issues.
          // The menu grid will now sit naturally below this header with padding.
        ],
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context) {
    // Using a list of map data for easier iteration
    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': Icons.people,
        'label': 'Manage Members',
        'screen': const MemberListScreen(),
      },
      {
        'icon': Icons.monetization_on,
        'label': 'Manage Loans',
        'screen': const LoanListScreen(),
      },
      {
        'icon': Icons.business_center,
        'label': 'Coop Center',
        'screen': const CoopCenterScreen(),
      },
      {
        'icon': Icons.bar_chart,
        'label': 'View Reports',
        'screen': const ReportsDashboardScreen(),
      },
      {'icon': Icons.receipt_long, 'label': 'Bills', 'color': Colors.blue},
      {'icon': Icons.savings, 'label': 'GSave', 'color': Colors.blue},
      {'icon': Icons.shield, 'label': 'GInsure', 'color': Colors.blue},
      {'icon': Icons.shopping_bag, 'label': 'GLife', 'color': Colors.blue},
      {'icon': Icons.phone_android, 'label': 'Load', 'color': Colors.blue},
      {'icon': Icons.more_horiz, 'label': 'More', 'color': Colors.blue},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      // Shift upwards to overlap slightly with the header comfortably if desired,
      // BUT for this fix, we will keep it simple and clean below the header
      // as per "overlap issues" complaint, explicitly separating them visually
      // or using negative margin carefully.
      // Let's use negative margin to create the "floating card" effect CORRECTLY.
      // transform: Matrix4.translationValues(0, -20, 0),
      // actually, let's keep it clean separate first as per user request to fix "overlap".
      // If they want the floating card, they can ask, but "overlap is broken" implies
      // we should maybe just separate them or make sure it fits.
      // I will put it simply below for now to guarantee no broken overlap.
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5, // 5 icons per row as per screenshot
          mainAxisSpacing: 8,
          crossAxisSpacing: 4,
          childAspectRatio: 0.7, // Taller to fit multiline labels
        ),
        itemCount: menuItems.length,
        itemBuilder: (context, index) {
          final item = menuItems[index];
          return InkWell(
            onTap: () {
              if (item.containsKey('screen')) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => item['screen'] as Widget,
                  ),
                );
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item['icon'],
                    color: const Color(0xFF0052CC),
                    size: 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item['label'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.visible,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, String action) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (action.isNotEmpty)
            TextButton(
              onPressed: () {},
              child: Text(
                action,
                style: const TextStyle(color: Color(0xFF0052CC)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 100,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0052CC), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'CASHBACK BONANZA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Get up to ₱100 back on your first bill payment!',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
