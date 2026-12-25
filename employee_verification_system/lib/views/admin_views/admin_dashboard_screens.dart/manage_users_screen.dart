import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String searchQuery = '';

  Future<void> showEditDialog(
    String docId,
    Map<String, dynamic> userData,
  ) async {
    final nameController = TextEditingController(text: userData['name'] ?? '');
    final surnameController = TextEditingController(
      text: userData['surname'] ?? '',
    );
    final emailController = TextEditingController(
      text: userData['email'] ?? '',
    );
    final idController = TextEditingController(
      text: userData['southAfricanId'] ?? '',
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit User Details'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: surnameController,
                decoration: const InputDecoration(labelText: 'Surname'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: idController,
                decoration: const InputDecoration(labelText: 'ID Number'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _firestore.collection('users').doc(docId).update({
                'name': nameController.text.trim(),
                'surname': surnameController.text.trim(),
                'email': emailController.text.trim(),
                'southAfricanId': idController.text.trim(),
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User details updated')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> deleteUserFromAuth(String uid) async {
    final url = Uri.parse('https://your-backend-url/deleteUser?uid=$uid');
    try {
      final response = await http.get(url);
      if (response.statusCode != 200) {
        throw Exception('Auth deletion failed: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error deleting from Auth: $e');
    }
  }

  Future<void> deleteUserEverywhere(String uid, String docId) async {
    // Delete from users
    await _firestore.collection('users').doc(docId).delete();

    // Delete from verifications
    final verifications = await _firestore
        .collection('verifications')
        .where('uid', isEqualTo: uid)
        .get();
    for (var doc in verifications.docs) {
      await doc.reference.delete();
    }

    // Delete from audit_logs
    final audits = await _firestore
        .collection('audit_logs')
        .where('uid', isEqualTo: uid)
        .get();
    for (var doc in audits.docs) {
      await doc.reference.delete();
    }

    // Delete from support_requests
    final supports = await _firestore
        .collection('support_requests')
        .where('uid', isEqualTo: uid)
        .get();
    for (var doc in supports.docs) {
      await doc.reference.delete();
    }

    // Delete from notifications
    final notes = await _firestore
        .collection('notifications')
        .where('uid', isEqualTo: uid)
        .get();
    for (var doc in notes.docs) {
      await doc.reference.delete();
    }

    // Delete from Firebase Auth via backend
    await deleteUserFromAuth(uid);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: const Text('Manage Users'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: _firestore.collection('verifications').get(),
        builder: (context, verificationSnapshot) {
          if (!verificationSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final verificationMap = {
            for (var doc in verificationSnapshot.data!.docs)
              doc['uid']: doc.data() as Map<String, dynamic>,
          };

          return StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('users').snapshots(),
            builder: (context, userSnapshot) {
              if (!userSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final filtered = userSnapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final email = data['email']?.toString().toLowerCase() ?? '';
                final id = data['idNumber']?.toString().toLowerCase() ?? '';
                return searchQuery.isEmpty ||
                    email.contains(searchQuery) ||
                    id.contains(searchQuery);
              }).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    'No employees found.',
                    style: TextStyle(color: textColor),
                  ),
                );
              }

              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final data = filtered[index].data() as Map<String, dynamic>;
                  final name = data['name'] ?? 'No name';
                  final surname = data['surname'] ?? '';
                  final fullName = '$name $surname'.trim();
                  final email = data['email'] ?? 'No email';
                  final idNumber = data['southAfricanId'] ?? 'N/A';
                  final uid = data['uid'] ?? 'Unknown';
                  final docId = filtered[index].id;

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    elevation: 3,
                    color: theme.cardColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Name: $fullName',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Email: $email',
                            style: TextStyle(color: textColor),
                          ),
                          Text('UID: $uid', style: TextStyle(color: textColor)),
                          Text(
                            'ID Number: $idNumber',
                            style: TextStyle(color: textColor),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.edit,
                                  color: theme.colorScheme.primary,
                                ),
                                onPressed: () {
                                  showEditDialog(docId, data);
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete,
                                  color: theme.colorScheme.error,
                                ),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Confirm Delete'),
                                      content: Text(
                                        'Remove employee "$email"?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await deleteUserEverywhere(uid, docId);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Employee fully removed'),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
