import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:employee_verification_system/models/profile_model.dart';
import 'package:employee_verification_system/viewmodels/profile_viewmodel.dart';
import 'package:employee_verification_system/views/widgets/profile_widgets/profile_details.dart';
import 'package:employee_verification_system/views/widgets/profile_widgets/profile_image.dart';
import 'package:employee_verification_system/views/widgets/profile_widgets/update_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfilePageScreen extends StatefulWidget {
  const ProfilePageScreen({super.key});

  @override
  State<ProfilePageScreen> createState() => _ProfilePageScreenState();
}

class _ProfilePageScreenState extends State<ProfilePageScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _userModel;
  bool _isLoading = true;

  Future<void> fetchUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await _firestore
        .collection('employees')
        .where('uid', isEqualTo: uid)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        _userModel = UserModel.fromFirestore(snapshot.docs.first);
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    Provider.of<ProfileViewModel>(context, listen: false).loadUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final profileViewModel = Provider.of<ProfileViewModel>(context);
    final user = profileViewModel.user;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: const Text('Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: ProfileImage()),
                  const SizedBox(height: 16),
                  Text(
                    'Your Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ProfileDetails(user: user),
                  const SizedBox(height: 24),
                  UpdateButton(profileViewModel: profileViewModel),
                ],
              ),
            ),
    );
  }
}
