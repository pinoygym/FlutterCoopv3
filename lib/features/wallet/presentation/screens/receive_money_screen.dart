import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../features/member_dashboard/services/qr_service.dart';
import '../../../../providers/data_providers.dart';

class ReceiveMoneyScreen extends ConsumerWidget {
  const ReceiveMoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Receive Money')),
      body: Center(
        child: authState.when(
          data: (state) {
            if (state.session?.user == null) {
              return const Text('Login required');
            }
            final userId = state.session!.user.id;
            final profileAsync = ref.watch(userRoleProvider(userId));

            return profileAsync.when(
              data: (profile) {
                if (profile == null) return const Text('Profile not found');
                final memberId = profile['id'].toString();
                final name = profile['name'];

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    QrImageView(
                      data: QRService.generateQRData(memberId, name: name),
                      version: QrVersions.auto,
                      size: 250.0,
                      backgroundColor: Colors.white,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      name ?? 'Member',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Scan to pay to ${name ?? 'this member'}'),
                  ],
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, s) => Text('Error loading profile: $e'),
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (e, s) => Text('Error: $e'),
        ),
      ),
    );
  }
}
