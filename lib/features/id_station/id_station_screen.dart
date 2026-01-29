import 'package:flutter/material.dart';

class IDStationScreen extends StatelessWidget {
  const IDStationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ID Station')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildIDCardPreview(),
            const SizedBox(height: 32),
            const Text(
              'Select Member to Print',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            // Placeholder for member selection list
            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: const Column(
                children: [
                  Icon(Icons.search, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('Search functionality coming soon'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIDCardPreview() {
    return AspectRatio(
      aspectRatio: 1.586, // Standard ID card ratio (85.6mm / 54mm)
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              // Top Bar
              Container(
                height: 60,
                color: const Color(0xFF004D20), // Heritage Green
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'BUKIDNON PLANTERS',
                      style: TextStyle(
                        color: Color(0xFFD4AF37), // Gold
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'COOP',
                      style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10),
                    ),
                  ],
                ),
              ),
              // Body
              Expanded(
                child: Container(
                  color: const Color(0xFFFDFCF0), // Cream/Offwhite
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Photo
                      Container(
                        width: 80,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF004D20),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'RAMON BAUTISTA',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                            Text(
                              'Rice Farmer'.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'ID: 24-08-001-A',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Color(0xFF004D20),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // QR
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom
              Container(
                height: 24,
                color: const Color(0xFF004D20),
                alignment: Alignment.center,
                child: const Text(
                  'VALID UNTIL 12/2027',
                  style: TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 10,
                    letterSpacing: 2.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
