import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GenericUploadScreen extends StatefulWidget {
  final String title;
  final String firestoreField;
  final String storageFolder;
  final String description;

  const GenericUploadScreen({
    super.key,
    required this.title,
    required this.firestoreField,
    required this.storageFolder,
    required this.description,
  });

  @override
  State<GenericUploadScreen> createState() => _GenericUploadScreenState();
}

class _GenericUploadScreenState extends State<GenericUploadScreen> {
  PlatformFile? selectedFile;
  bool isUploading = false;
  String uploadStatus = '';

  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedFile = result.files.first;
        uploadStatus = '';
      });
    }
  }

  Future<void> uploadFile() async {
    if (selectedFile == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final uid = user.uid;
    final fileName =
        '${widget.firestoreField}_${uid}_${DateTime.now().millisecondsSinceEpoch}.${selectedFile!.extension}';
    final storageRef = FirebaseStorage.instance.ref().child(
      '${widget.storageFolder}/$fileName',
    );

    setState(() => isUploading = true);

    try {
      await storageRef.putData(selectedFile!.bytes!);
      final downloadUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('verifications')
          .doc(uid)
          .set({
            '${widget.firestoreField}Url': downloadUrl,
            '${widget.firestoreField}Name': fileName,
            'timestamp': Timestamp.now(),
          }, SetOptions(merge: true));

      setState(() {
        uploadStatus = '✅ ${widget.title} uploaded successfully';
        selectedFile = null;
      });
    } catch (e) {
      setState(() {
        uploadStatus = '❌ Upload failed: ${e.toString()}';
      });
    } finally {
      setState(() => isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.description,
              style: TextStyle(fontSize: 16, color: theme.hintColor),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.attach_file),
              label: const Text('Select File'),
              onPressed: pickFile,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
            ),
            if (selectedFile != null) ...[
              const SizedBox(height: 16),
              Text(
                'Selected File: ${selectedFile!.name}',
                style: TextStyle(color: textColor),
              ),
            ],
            const Spacer(),
            if (isUploading)
              const Center(child: CircularProgressIndicator())
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.cloud_upload),
                  label: const Text('Upload'),
                  onPressed: uploadFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (uploadStatus.isNotEmpty)
              Text(
                uploadStatus,
                style: TextStyle(color: theme.colorScheme.secondary),
              ),
          ],
        ),
      ),
    );
  }
}
