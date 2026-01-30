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

  /// Get member id
  String get memberId {
    if (memberData == null && qrData != null) {
      return qrData!['id'] as String? ?? 'Unknown';
    }
    return memberData?['id'] as String? ?? 'Unknown';
  }
}
