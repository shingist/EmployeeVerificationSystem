import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/details_submission_screen.dart';

class ViewStatusScreen extends StatefulWidget {
  final String uid;
  const ViewStatusScreen({super.key, required this.uid});

  @override
  State<ViewStatusScreen> createState() => _ViewStatusScreenState();
}

class _ViewStatusScreenState extends State<ViewStatusScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String status = "Unverified";
  String userName = "Employee";
  String email = "";
  DateTime? submittedAt;
  DateTime? estimatedCompletion;

  @override
  void initState() {
    super.initState();
    fetchUserInfo();
  }

  Future<void> fetchUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    email = user?.email ?? "";
    userName = email.isNotEmpty ? email.split('@')[0] : "Employee";

    try {
      final snapshot = await _firestore
          .collection('verifications')
          .where('uid', isEqualTo: widget.uid)
          .get(const GetOptions(source: Source.server)); // 👈 Force fresh data

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        status = data['status'] ?? "Pending";

        final submittedTimestamp = data['submittedAt'] ?? data['submitted_at'];
        if (submittedTimestamp is Timestamp) {
          submittedAt = submittedTimestamp.toDate();
          estimatedCompletion = submittedAt?.add(const Duration(days: 3));
        }
      }

      setState(() {});
    } catch (e) {
      setState(() {
        status = "Unverified";
      });
    }
  }

  void _showVerificationDialog(String uid, {bool isResubmission = false}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          isResubmission ? 'Re-Submit Verification' : 'Start Verification',
        ),
        content: Text(
          isResubmission
              ? 'Do you want to re-submit your employment details for verification?'
              : 'Do you want to begin submitting your employment details?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailsSubmissionScreen(uid: uid),
                ),
              );
            },
            child: const Text('Proceed'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusHeader() {
    final theme = Theme.of(context);
    IconData icon;
    Color color;
    String label;

    switch (status) {
      case 'Pending':
        icon = Icons.hourglass_top;
        color = Colors.orange;
        label = 'Your verification status: Pending';
        break;
      case 'Approved':
        icon = Icons.verified;
        color = Colors.green;
        label = 'Your verification status: Approved';
        break;
      case 'Rejected':
        icon = Icons.cancel;
        color = Colors.red;
        label = 'Your verification status: Rejected';
        break;
      default:
        icon = Icons.warning_amber_rounded;
        color = Colors.grey;
        label = 'Your verification status: Unverified';
    }

    return Row(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontSize: 18, color: color)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: const Text('Verification Status'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            Row(
              children: [
                Icon(Icons.waving_hand, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, $userName',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(
                      email,
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildStatusHeader(),
            const SizedBox(height: 16),
            if (submittedAt != null)
              Text(
                'Last Update: ${submittedAt!.toLocal().toString().split(' ')[0]}',
                style: TextStyle(fontSize: 16, color: textColor),
              ),
            if (estimatedCompletion != null)
              Text(
                'Estimated Completion: ${estimatedCompletion!.toLocal().toString().split(' ')[0]}',
                style: TextStyle(fontSize: 16, color: textColor),
              ),
            const SizedBox(height: 24),

            if (status == 'Unverified') ...[
              Text(
                'You haven’t verified your employment yet. To confirm your role at the National Treasury of South Africa, please begin the verification process.',
                style: TextStyle(fontSize: 16, color: textColor),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _showVerificationDialog(widget.uid),
                icon: const Icon(Icons.verified_user),
                label: const Text('Start Verification'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ] else if (status == 'Pending') ...[
              Text(
                'Your verification is under review by HR/Admin. You’ll be notified once it’s approved or rejected.',
                style: TextStyle(fontSize: 16, color: textColor),
              ),
            ] else if (status == 'Approved') ...[
              Text(
                '✅ You are verified. Welcome aboard!',
                style: TextStyle(fontSize: 16, color: Colors.green),
              ),
            ] else if (status == 'Rejected') ...[
              Text(
                '❌ Your verification was rejected. You may resubmit your details.',
                style: TextStyle(fontSize: 16, color: Colors.red),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () =>
                    _showVerificationDialog(widget.uid, isResubmission: true),
                icon: const Icon(Icons.refresh),
                label: const Text('Re-Submit Verification'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
