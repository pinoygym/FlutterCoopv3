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
    final cleanData = qrData.trim();
    try {
      // Try to parse as JSON first
      final decoded = jsonDecode(cleanData) as Map<String, dynamic>;

      // If JSON has an ID that looks like "MEM-001", clean it up there too if needed
      if (decoded.containsKey('id')) {
        final rawId = decoded['id'].toString();
        if (rawId.toUpperCase().startsWith('MEM-')) {
          final numericPart = rawId.replaceAll(RegExp(r'[^0-9]'), '');
          if (numericPart.isNotEmpty) {
            // We can return the cleaned numeric ID, which matches our DB assumption (int id)
            // or keep the original if your DB stores "MEM-001" as a string.
            // Based on the user prompt "equivalent ID number", we assume extracting the number is correct.
            final idVal = int.tryParse(numericPart)?.toString();
            if (idVal != null) {
              decoded['id'] = idVal;
            }
          }
        }
      }
      return decoded;
    } catch (e) {
      // If not JSON, try to extract ID from various formats

      // 0. Handle "MEM-XXX" specific format (e.g. MEM-001)
      if (cleanData.toUpperCase().startsWith('MEM-')) {
        final numericPart = cleanData.replaceAll(RegExp(r'[^0-9]'), '');
        if (numericPart.isNotEmpty) {
          final idVal = int.tryParse(numericPart);
          if (idVal != null) {
            return {'id': idVal.toString(), 'type': 'member_id_formatted'};
          }
        }
      }

      // 1. Check if it's a URL ending in a number (e.g. https://domain.com/12345)
      // This handles cases where QR codes are actually profile links
      final uri = Uri.tryParse(cleanData);
      if (uri != null && uri.hasScheme && uri.pathSegments.isNotEmpty) {
        final lastSegment = uri.pathSegments.last;
        if (int.tryParse(lastSegment) != null) {
          return {'id': lastSegment, 'type': 'member_id_url'};
        }
      }

      // 2. Check if it's just a number (Physical ID card)
      if (int.tryParse(cleanData) != null) {
        return {'id': cleanData, 'type': 'member_id'};
      }

      // 3. Try to extract first sequence of digits if it's a mixed string (e.g. "ID: 12345")
      // Careful: This is a fallback and might be risky, but useful for broad compatibility
      final digitMatch = RegExp(r'\d+').firstMatch(cleanData);
      if (digitMatch != null) {
        return {'id': digitMatch.group(0), 'type': 'member_id_extracted'};
      }

      // Fallback: return as is, let the caller validation fail if needed
      return {'id': cleanData, 'type': 'unknown'};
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
