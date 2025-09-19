import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kmrldb/data/cloudinary_service.dart';
import 'package:kmrldb/presentation/pages/screens/documentsscreens/documentdetailsscreen.dart';
import 'package:kmrldb/data/ai_service.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class FileUploadProvider with ChangeNotifier {
  bool isLoading = false;
  String? uploadedFileURL;
  String? extractedText;
  String? cloudinaryUrl;

  Future<void> pickAndProcessFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'], // allow all three
      );

      if (result == null) return;

      isLoading = true;
      notifyListeners();

      final fileName = result.files.single.name;
      final filePath = result.files.single.path;
      final fileBytes = result.files.single.bytes;

      if (filePath != null) {
  cloudinaryUrl = await CloudinaryService.uploadImage(File(filePath));
}

if (cloudinaryUrl == null) {
  debugPrint("Cloudinary upload failed");
  isLoading = false;
  notifyListeners();
  return;
}

uploadedFileURL = cloudinaryUrl;

      // Extract text
      String text = '';
      if (fileName.toLowerCase().endsWith('.pdf')) {
        try {
          final bytes = fileBytes ?? File(filePath!).readAsBytesSync();
          final document = PdfDocument(inputBytes: bytes);

          for (int i = 0; i < document.pages.count; i++) {
            text += PdfTextExtractor(
              document,
            ).extractText(startPageIndex: i, endPageIndex: i);
          }

          document.dispose();
        } catch (e) {
          text = 'Failed to extract text from PDF: $e';
        }
      } else if (fileName.toLowerCase().endsWith('.docx')) {
        try {
          // TODO: implement DOCX extraction if you add a package
        } catch (e) {
          text = 'Failed to extract text from DOCX: $e';
        }
      }

      extractedText = text;

      // Store file info in Firestore
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final docRef = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('documents')
            .add({
              'filename': fileName,
              'url': uploadedFileURL,
              'uploadedAt': FieldValue.serverTimestamp(),
              'uploadedBy': user.uid,
              'extractedText': extractedText ?? '',
            });

        // Navigate to DocumentDetailsScreen with real docId and extracted text
        try {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => DocumentDetailsScreen(
                    docId: docRef.id,
                    title: uploadedFileURL ?? 'No Title',
                    url: uploadedFileURL ?? '',
                    extractedText: extractedText ?? '',
                  ),
            ),
          );
        } catch (e) {
          debugPrint('Navigation failed: $e');
        }

        // Fire-and-forget: summarize the extracted text and get a designation
        (() async {
          try {
            final map = await AiService.summarizeAndDesignate(
              extractedText ?? '',
            );
            final summary = map['summary'] ?? '';
            final designation = map['designation'] ?? 'Pending';
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .collection('documents')
                .doc(docRef.id)
                .update({'summary': summary, 'designation': designation});
          } catch (e) {
            debugPrint('AI summarize+designate failed: $e');
          }
        }());
      } else {
        debugPrint('User not signed in; saved document without navigation');
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint('Error during file processing: $e');
    }
  }
}

/// Page to preview extracted text
