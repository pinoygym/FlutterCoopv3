import 'package:flutter/material.dart';

class FarmManagementScreen extends StatelessWidget {
  const FarmManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample data derived from reference app
    final farms = [
      {
        'id': 'FARM-001',
        'name': 'Bautista Rice Terraces',
        'crop': 'Rice (Palay)',
        'size': '4.5',
        'location': '15.48, 120.97',
        'owner': 'Ramon Bautista',
      },
      {
        'id': 'FARM-002',
        'name': 'La Trinidad High Peaks',
        'crop': 'Carrots & Cabbage',
        'size': '1.2',
        'location': '16.45, 120.58',
        'owner': 'Elena Santos',
      },
      {
        'id': 'FARM-004',
        'name': 'Malagos Cacao Estate',
        'crop': 'Cacao',
        'size': '12.5',
        'location': '7.19, 125.45',
        'owner': 'Teresa Magbanua',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Farm Management')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Agricultural Assets',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF004D20),
              ),
            ),
            const Text(
              'Visualizing agricultural land and crop assets.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Map Placeholder
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('Satellite Map View (Placeholder)'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Farm List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: farms.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final farm = farms[index];
                return _buildFarmCard(
                  name: farm['name']!,
                  crop: farm['crop']!,
                  size: farm['size']!,
                  owner: farm['owner']!,
                  location: farm['location']!,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmCard({
    required String name,
    required String crop,
    required String size,
    required String owner,
    required String location,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.green[100]!),
                    ),
                    child: Text(
                      crop.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ),
                ],
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 12),
          Text(owner, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildIconText(Icons.straighten, '$size ha'),
              const SizedBox(width: 16),
              _buildIconText(Icons.location_on, location),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
