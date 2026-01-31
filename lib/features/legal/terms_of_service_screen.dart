import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Terms of Service',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              '1. Acceptance of Terms',
              'By accessing and using this application, you accept and agree to be bound by the terms and provision of this agreement.',
            ),
            _buildSection(
              '2. Provision of Services',
              'CoopLink is constantly innovating in order to provide the best possible experience for its users. You acknowledge and agree that the form and nature of the services which CoopLink provides may change from time to time without prior notice to you.',
            ),
            _buildSection(
              '3. Use of the Services by You',
              'In order to access certain Services, you may be required to provide information about yourself (such as identification or contact details) as part of the registration process for the Service, or as part of your continued use of the Services.',
            ),
            _buildSection(
              '4. Your Passwords and Account Security',
              'You agree and understand that you are responsible for maintaining the confidentiality of passwords associated with any account you use to access the Services.',
            ),
            _buildSection(
              '5. Privacy and Your Personal Information',
              'For information about CoopLink\'s data protection practices, please read our privacy policy. This policy explains how we treat your personal information, and protect your privacy, when you use the Services.',
            ),
            const SizedBox(height: 48),
            Center(
              child: Text(
                'Last updated: January 30, 2026',
                style: GoogleFonts.inter(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF64748B),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
