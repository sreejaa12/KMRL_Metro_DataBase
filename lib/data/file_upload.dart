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

  Future<void> pickAndProcessFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result == null) return;

      isLoading = true;
      notifyListeners();

      final fileName = result.files.single.name;
      final filePath = result.files.single.path;
      final fileBytes = result.files.single.bytes;

      // 1️⃣ Upload to Cloudinary
      if (filePath != null) {
        uploadedFileURL = await CloudinaryService.uploadImage(File(filePath));
      }

      if (uploadedFileURL == null) {
        debugPrint("Cloudinary upload failed");
        isLoading = false;
        notifyListeners();
        return;
      }

      // 2️⃣ Extract text (PDF only for now)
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
        text = 'DOCX extraction not implemented yet';
      }

      extractedText = text;

      // 3️⃣ Store initial file info in Firestore (uploader only)
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final firestore = FirebaseFirestore.instance;

        final docRef = await firestore
            .collection('users')
            .doc(user.uid)
            .collection('documents')
            .add({
              'filename': fileName,
              'url': uploadedFileURL,
              'uploadedAt': FieldValue.serverTimestamp(),
              'uploadedBy': user.uid,
              'extractedText': extractedText ?? '',
              'summary': '',
              'designation': 'Pending',
            });

        // Navigate to details page (optional)
        try {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => DocumentDetailsScreen(
                    docId: docRef.id,
                    title: fileName,
                    url: uploadedFileURL ?? '',
                    extractedText: extractedText ?? '',
                  ),
            ),
          );
        } catch (e) {
          debugPrint('Navigation failed: $e');
        }

        // 4️⃣ Fire-and-forget → Call AI for summary + designation
        (() async {
          try {
            final map = await AiService.summarizeAndDesignate(
              extractedText ?? '',
            );
            final summary = map['summary'] ?? '';
            final designation = map['designation'] ?? 'Pending';

            final docData = {
              'filename': fileName,
              'url': uploadedFileURL,
              'uploadedAt': FieldValue.serverTimestamp(),
              'uploadedBy': user.uid,
              'extractedText': extractedText ?? '',
              'summary': summary,
              'designation': designation,
            };

            // Update uploader’s document
            await firestore
                .collection('users')
                .doc(user.uid)
                .collection('documents')
                .doc(docRef.id)
                .set(docData);

            // 5️⃣ Distribute doc to all receivers with same designation
            final receivers =
                await firestore
                    .collection('users')
                    .where('designation', isEqualTo: designation)
                    .get();

            for (var receiver in receivers.docs) {
              // Skip distributing to the uploader themselves (already saved above)
              if (receiver.id == user.uid) continue;

              // Create a unique document ID for each recipient
              final receiverDocId =
                  firestore
                      .collection('users')
                      .doc(receiver.id)
                      .collection('documents')
                      .doc();

              await firestore
                  .collection('users')
                  .doc(receiver.id)
                  .collection('documents')
                  .doc(receiverDocId.id)
                  .set({
                    ...docData,
                    // Link back to original doc so dashboard can deduplicate
                    'sourceDocId': docRef.id,
                    'senderUid': user.uid,
                  });
            }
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
