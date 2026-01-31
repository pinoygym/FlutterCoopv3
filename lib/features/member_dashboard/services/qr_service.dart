import 'dart:convert';

/// Service for generating and managing QR codes for member identification
class QRService {
  /// Generate QR code data from member information
  ///
  /// The QR code can contain either:
  /// 1. Simple format: Just the member ID (e.g., "2026-01-0007-A")
  /// 2. Extended format: JSON with comprehensive member details
  static String generateQRData(
    String memberId, {
    String? name,
    String? cooperative,
    String? phone,
    String? email,
    String? address,
    String? bloodType,
    String? emergencyContact,
    String? emergencyContactName,
    bool includeExtendedData = true,
  }) {
    if (!includeExtendedData) {
      return memberId;
    }

    final data = {
      'id': memberId,
      if (name != null) 'name': name,
      'cooperative': cooperative ?? 'BPACO',
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (bloodType != null) 'bloodType': bloodType,
      if (emergencyContact != null) 'emergencyContact': emergencyContact,
      if (emergencyContactName != null)
        'emergencyContactName': emergencyContactName,
      'type': 'member_id',
      'version': '2.0',
    };

    return jsonEncode(data);
  }

  /// Parse QR code data
  ///
  /// Handles both simple (string) and extended (JSON) formats
  static Map<String, dynamic> parseQRData(String qrData) {
    try {
      // Try to parse as JSON first
      final decoded = jsonDecode(qrData) as Map<String, dynamic>;
      return decoded;
    } catch (e) {
      // If not JSON, treat as simple member ID
      return {'id': qrData, 'type': 'member_id'};
    }
  }

  /// Validate member ID format
  ///
  /// Expected format: YYYY-MM-NNNN-X
  /// Example: 2026-01-0007-A
  static bool isValidMemberId(String memberId) {
    final pattern = RegExp(r'^\d{4}-\d{2}-\d{4}-[A-Z]$');
    return pattern.hasMatch(memberId);
  }

  /// Format member ID to standard format
  ///
  /// Ensures consistent formatting across the app
  static String formatMemberId(String memberId) {
    return memberId.toUpperCase().trim();
  }
}
