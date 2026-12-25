class EmployeeVerification {
  final String uid;
  final String fullName;
  final String idNumber;
  final String email;
  final String department;
  final String position;
  final String status;

  EmployeeVerification({
    required this.uid,
    required this.fullName,
    required this.idNumber,
    required this.email,
    required this.department,
    required this.position,
    required this.status,
  });

  factory EmployeeVerification.fromMap(Map<String, dynamic> data) {
    return EmployeeVerification(
      uid: data['uid'] ?? '',
      fullName: data['fullName'] ?? '',
      idNumber: data['idNumber'] ?? '',
      email: data['email'] ?? '',
      department: data['department'] ?? '',
      position: data['position'] ?? '',
      status: data['status'] ?? 'Pending',
    );
  }
}
