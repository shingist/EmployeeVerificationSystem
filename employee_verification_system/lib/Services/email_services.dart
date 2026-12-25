class EmailService {
  Future<void> sendConfirmationEmail({
    required String email,
    required String role,
    required Map<String, String?> data,
  }) async {
    final message = StringBuffer();
    message.writeln(
      "Thank you for registering as a $role.\n\nHere are your details:",
    );
    data.forEach((key, value) {
      message.writeln("$key: ${value ?? 'N/A'}");
    });
  }
}
