class VerificationRecord {
  final String uid;
  final String fullName;
  final String idNumber;
  final String department;
  final String position;
  final String status;

  VerificationRecord({
    required this.uid,
    required this.fullName,
    required this.idNumber,
    required this.department,
    required this.position,
    required this.status,
  });

  factory VerificationRecord.fromMap(Map<String, dynamic> data) {
    return VerificationRecord(
      uid: data['uid'] ?? '',
      fullName: data['fullName'] ?? '',
      idNumber: data['idNumber'] ?? '',
      department: data['department'] ?? '',
      position: data['position'] ?? '',
      status: data['status'] ?? 'Unverified',
    );
  }
}
