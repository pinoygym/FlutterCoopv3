import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/qr_service.dart';
import '../widgets/qr_code_card.dart';

/// Dedicated screen for displaying member QR code
class QRCodeScreen extends StatelessWidget {
  final Map<String, dynamic> memberData;

  const QRCodeScreen({super.key, required this.memberData});

  @override
  Widget build(BuildContext context) {
    final memberId = memberData['id']?.toString() ?? 'M-2024-001';
    final memberName = memberData['name']?.toString() ?? 'Member';
    final role = memberData['role']?.toString();

    // Generate QR data with extended information
    final qrData = QRService.generateQRData(
      memberId,
      name: memberName,
      cooperative: 'BPACO',
      phone: memberData['phone']?.toString(),
      email: memberData['email']?.toString(),
      address: memberData['address']?.toString(),
      bloodType: memberData['blood_type']?.toString(),
      emergencyContact: memberData['emergency_contact']?.toString(),
      emergencyContactName: memberData['emergency_contact_name']?.toString(),
      includeExtendedData: true,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My QR Code',
          style: GoogleFonts.inter(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Color(0xFF0F172A)),
            onPressed: () {
              // TODO: Implement share functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Share functionality coming soon'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Text
            Text(
              'Show this QR code for verification',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: const Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // QR Code Card
            QRCodeCard(
              qrData: qrData,
              memberId: memberId,
              memberName: memberName,
              role: role,
              showLogo: true,
            ),

            const SizedBox(height: 24),

            // Action Buttons
            _buildActionButton(
              context,
              icon: Icons.download_rounded,
              label: 'Download QR Code',
              onTap: () {
                // TODO: Implement download functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Download functionality coming soon'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            _buildActionButton(
              context,
              icon: Icons.copy_rounded,
              label: 'Copy Member ID',
              onTap: () {
                Clipboard.setData(ClipboardData(text: memberId));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Member ID copied: $memberId'),
                    duration: const Duration(seconds: 2),
                    backgroundColor: const Color(0xFF10B981),
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            // Information Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Color(0xFF10B981),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'About Your QR Code',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This QR code contains your member identification information and can be used for:',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoItem('• Member verification at cooperative events'),
                  _buildInfoItem('• Quick check-in at facilities'),
                  _buildInfoItem('• Transaction authentication'),
                  _buildInfoItem('• Access to member-only services'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF10B981), size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 13,
          color: const Color(0xFF64748B),
          height: 1.5,
        ),
      ),
    );
  }
}
