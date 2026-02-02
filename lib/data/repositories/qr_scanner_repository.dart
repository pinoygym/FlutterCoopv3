import 'base_repository.dart';
import '../../features/qr_scanner/models/verification_result.dart';
import '../../features/member_dashboard/services/qr_service.dart';

class QRScannerRepository extends BaseRepository {
  QRScannerRepository({super.client});

  /// Verify member by QR data
  Future<MemberVerificationResult> verifyMemberQR(String qrData) async {
    try {
      // Parse QR data
      final parsedData = QRService.parseQRData(qrData);

      // Extract member ID
      final memberId = parsedData['id'] as String?;
      if (memberId == null || memberId.isEmpty) {
        throw Exception('Invalid QR code: No member ID found');
      }

      // Validate that ID is numeric (since DB expects integer id)
      if (int.tryParse(memberId) == null) {
        throw Exception(
          'Invalid Member ID format: "$memberId". Expected a numeric ID.',
        );
      }

      // Fetch member details from database
      final response = await client
          .from('members')
          .select()
          .eq('id', memberId)
          .single();

      return MemberVerificationResult(
        isValid: true,
        memberData: response,
        qrData: parsedData,
      );
    } catch (e) {
      return MemberVerificationResult(isValid: false, error: e.toString());
    }
  }
}
