import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class VerificationService {
  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  String buildDocId(String employeeNumber, String saIdNumber) {
    final raw = '$employeeNumber\_$saIdNumber';
    return sha1.convert(utf8.encode(raw)).toString();
  }

  Future<void> upsertVerification({
    required String fullName,
    required String department,
    required String position,
    required String saIdNumber,
    required String employeeNumber,
  }) async {
    final docId = buildDocId(employeeNumber, saIdNumber);
    await _db.collection("verifications").doc(docId).set({
      "fullName": fullName,
      "department": department,
      "position": position,
      "saIdNumber": saIdNumber,
      "employeeNumber": employeeNumber,
      "status": "Under Review",
      "timestamp": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<String> uploadSelfie({
    required File selfieFile,
    required String employeeNumber,
    required String saIdNumber,
  }) async {
    final docId = buildDocId(employeeNumber, saIdNumber);
    final ref = _storage.ref().child('selfies/$docId.jpg');
    await ref.putFile(selfieFile);
    final url = await ref.getDownloadURL();
    await _db.collection('verifications').doc(docId).set({
      'selfieUrl': url,
    }, SetOptions(merge: true));
    return url;
  }

  /// ✅ NEW METHOD: Supports Web and Mobile file uploads
  Future<void> uploadVerificationFile({
    required XFile? file,
    required Uint8List? fileBytes,
    required String fileName,
    required String employeeNumber,
    required String saIdNumber,
    required String fileType,
  }) async {
    final docId = buildDocId(employeeNumber, saIdNumber);
    final ref = _storage.ref().child('verifications/$docId/$fileName');

    // Upload based on platform
    if (fileBytes != null) {
      await ref.putData(fileBytes);
    } else if (file != null) {
      await ref.putFile(File(file.path));
    } else {
      throw Exception('No file data provided');
    }

    final url = await ref.getDownloadURL();

    await _db.collection('verifications').doc(docId).set({
      'uploadedFileUrl': url,
      'uploadedFileType': fileType,
    }, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> verificationStream({
    required String employeeNumber,
    required String saIdNumber,
  }) {
    final docId = buildDocId(employeeNumber, saIdNumber);
    return _db.collection("verifications").doc(docId).snapshots();
  }
}
