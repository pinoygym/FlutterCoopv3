import 'package:supabase_flutter/supabase_flutter.dart';
import '../../member_dashboard/services/qr_service.dart';

/// Service for scanning and verifying member QR codes
class ScannerService {
  final SupabaseClient _supabase;

  ScannerService({SupabaseClient? client})
    : _supabase = client ?? Supabase.instance.client;

  /// Verify a member QR code and return member information
  Future<MemberVerificationResult> verifyMemberQR(String qrData) async {
    try {
      // Parse QR data
      final parsedData = QRService.parseQRData(qrData);

      // Extract member ID
      final memberId = parsedData['id'] as String?;
      if (memberId == null || memberId.isEmpty) {
        throw Exception('Invalid QR code: No member ID found');
      }

      // Validate member ID format
      if (!QRService.isValidMemberId(memberId)) {
        throw Exception('Invalid member ID format');
      }

      // Fetch member details from database
      final response = await _supabase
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

/// Result of member verification
class MemberVerificationResult {
  final bool isValid;
  final Map<String, dynamic>? memberData;
  final Map<String, dynamic>? qrData;
  final String? error;

  const MemberVerificationResult({
    required this.isValid,
    this.memberData,
    this.qrData,
    this.error,
  });

  /// Check if member is active
  bool get isActiveMember {
    if (memberData == null) {
      return false;
    }
    final status = memberData!['status'] as String?;
    return status == 'active' || status == 'Active';
  }

  /// Get member name
  String get memberName {
    if (memberData == null) {
      return 'Unknown';
    }
    return memberData!['name'] as String? ?? 'Unknown';
  }

  /// Get member ID
  String get memberId {
    if (memberData == null && qrData != null) {
      return qrData!['id'] as String? ?? 'Unknown';
    }
    return memberData?['id'] as String? ?? 'Unknown';
  }
}
