import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class FileUploadProvider with ChangeNotifier {
  bool isLoading = false;
  String? uploadedFileURL;

  /// Pick a file locally and store only the URL in Firestore
  Future<void> pickAndStoreFileLink() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result == null) return;

      isLoading = true;
      notifyListeners();

      final fileName = result.files.single.name;

      // In this version, we do NOT upload the file.
      // Replace this with your actual hosted file URL or keep as mock link
      final fileUrl = "https://example.com/files/$fileName";

      uploadedFileURL = fileUrl;

      // Save file info to Firestore
      await FirebaseFirestore.instance.collection("documents").add({
        "filename": fileName,
        "url": fileUrl,
        "uploadedAt": DateTime.now(),
      });

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint("Failed to store file link: $e");
    }
  }
}
