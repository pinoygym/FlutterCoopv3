import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/verification_result.dart';

/// Screen for displaying member verification results
class MemberVerificationScreen extends StatelessWidget {
  final MemberVerificationResult verificationResult;

  const MemberVerificationScreen({super.key, required this.verificationResult});

  @override
  Widget build(BuildContext context) {
    if (!verificationResult.isValid) {
      return _buildErrorScreen(context);
    }

    return _buildSuccessScreen(context);
  }

  Widget _buildErrorScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Verification Failed',
          style: GoogleFonts.inter(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 64),
              ),
              const SizedBox(height: 24),
              Text(
                'Invalid QR Code',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                verificationResult.error ?? 'The QR code could not be verified',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Scan Again',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessScreen(BuildContext context) {
    final member = verificationResult.memberData!;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Member Verified',
          style: GoogleFonts.inter(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Verification Status
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: verificationResult.isActiveMember
                    ? const Color(0xFF10B981)
                    : Colors.orange,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    verificationResult.isActiveMember
                        ? Icons.check_circle
                        : Icons.warning,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          verificationResult.isActiveMember
                              ? 'Active Member'
                              : 'Inactive Member',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          verificationResult.isActiveMember
                              ? 'Member is in good standing'
                              : 'Member status is not active',
                          style: GoogleFonts.inter(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Member Information Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  // Profile Photo
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: const Color(
                      0xFF10B981,
                    ).withValues(alpha: 0.1),
                    backgroundImage: member['profile_image'] != null
                        ? NetworkImage(member['profile_image'])
                        : null,
                    child: member['profile_image'] == null
                        ? Text(
                            (member['name'] as String? ?? 'M')[0].toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF10B981),
                            ),
                          )
                        : null,
                  ),

                  const SizedBox(height: 16),

                  // Name
                  Text(
                    member['name'] as String? ?? 'Unknown',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 4),

                  // Role
                  Text(
                    member['role'] as String? ?? 'Member',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF64748B),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Member ID
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      member['id']?.toString() ?? 'Unknown',
                      style: GoogleFonts.robotoMono(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),

                  const Divider(height: 32),

                  // Contact Information
                  if (member['phone'] != null) ...[
                    _buildInfoRow(
                      Icons.phone,
                      'Phone',
                      member['phone'] as String,
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (member['email'] != null) ...[
                    _buildInfoRow(
                      Icons.email,
                      'Email',
                      member['email'] as String,
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (member['address'] != null) ...[
                    _buildInfoRow(
                      Icons.location_on,
                      'Address',
                      member['address'] as String,
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (member['blood_type'] != null) ...[
                    _buildInfoRow(
                      Icons.bloodtype,
                      'Blood Type',
                      member['blood_type'] as String,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                if (member['phone'] != null)
                  Expanded(
                    child: _buildActionButton(
                      context,
                      icon: Icons.phone,
                      label: 'Call',
                      color: Colors.blue,
                      onTap: () => _launchPhone(member['phone'] as String),
                    ),
                  ),
                if (member['phone'] != null && member['email'] != null)
                  const SizedBox(width: 12),
                if (member['email'] != null)
                  Expanded(
                    child: _buildActionButton(
                      context,
                      icon: Icons.email,
                      label: 'Email',
                      color: Colors.green,
                      onTap: () => _launchEmail(member['email'] as String),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF64748B)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
