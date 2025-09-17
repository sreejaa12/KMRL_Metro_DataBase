// import 'dart:convert';
// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:kmrldb/presentation/pages/screens/dashboard/reveiverdocuments_screen.dart';
// import 'package:syncfusion_flutter_pdf/pdf.dart';

// // Import your ReviewerDocumentscreen. Make sure the path is correct for your project.

// class FileUploadProvider with ChangeNotifier {
//   bool isLoading = false;
//   String? uploadedFileURL;
//   String? extractedText;
//   String? summary;
//   String? classifiedRole;

//   // IMPORTANT: Remember to run your app with the --dart-define flag
//   // flutter run --dart-define=GEMINI_API_KEY=YOUR_API_KEY_HERE
//   final String _apiKey = const String.fromEnvironment('GEMINI_API_KEY');

//   /// Calls Gemini API to get a summary and role classification in a JSON format.
//   Future<Map<String, String>> _getAnalysisFromGemini(String text) async {
//     if (_apiKey.isEmpty) {
//       debugPrint("API Key is missing. Please provide it via --dart-define.");
//       return {'summary': 'API Key not configured.', 'role': 'Error'};
//     }

//     // Define the list of roles for classification
//     final roles = [
//       "Station Controller", "Train Operator", "Junior Engineer",
//       "Maintenance Supervisor", "Finance Manager", "HR Executive",
//       "Legal Advisor", "Safety Officer", "Environmental Officer",
//       "Managing Director"
//     ];

//     // This prompt asks for a structured JSON response
//     final prompt = '''
//     Analyze the following text.
//     1.  Provide a concise summary.
//     2.  Classify the text into one of the following roles: ${roles.join(', ')}.
//     3.  If the text doesn't fit any role, classify it as 'Unclassified'.

//     Provide your response as a single, valid JSON object with two keys: "summary" and "role".

//     Text to analyze:
//     ---
//     $text
//     ''';

//     try {
//       final model = GenerativeModel(model: 'gemini-pro', apiKey: _apiKey);
//       final content = [Content.text(prompt)];
//       final response = await model.generateContent(content);

//       if (response.text != null) {
//         final jsonResponse = jsonDecode(response.text!);
//         return {
//           'summary': jsonResponse['summary'] as String? ?? 'No summary found.',
//           'role': jsonResponse['role'] as String? ?? 'Unclassified',
//         };
//       } else {
//          return {'summary': 'Failed to get a valid response.', 'role': 'Error'};
//       }
//     } catch (e) {
//       debugPrint("Error parsing Gemini JSON response: $e");
//       return {'summary': 'Failed to generate analysis.', 'role': 'Error'};
//     }
//   }

//   /// Main method to handle the entire file processing workflow.
//   Future<void> pickAndProcessFile(BuildContext context) async {
//     try {
//       final result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf', 'doc', 'docx'],
//       );

//       if (result == null) return;

//       isLoading = true;
//       notifyListeners();

//       final fileName = result.files.single.name;
//       final filePath = result.files.single.path;
//       final fileBytes = result.files.single.bytes;

//       // Note: In a real app, you would upload the file to Firebase Storage
//       // and get a download URL. For now, we are just using the file name.
//       uploadedFileURL = fileName;

//       // 1. Extract text from the file
//       String text = "";
//       if (fileName.toLowerCase().endsWith(".pdf")) {
//         try {
//           final bytes = fileBytes ?? File(filePath!).readAsBytesSync();
//           final document = PdfDocument(inputBytes: bytes);
//           for (int i = 0; i < document.pages.count; i++) {
//             text += PdfTextExtractor(document)
//                 .extractText(startPageIndex: i, endPageIndex: i);
//           }
//           document.dispose();
//         } catch (e) {
//           text = "Failed to extract text from PDF: $e";
//         }
//       } // Add else-if for .docx here if needed

//       extractedText = text;

//       // 2. Get analysis from Gemini API
//       if (extractedText != null && extractedText!.isNotEmpty) {
//         final analysisResult = await _getAnalysisFromGemini(extractedText!);
//         summary = analysisResult['summary'];
//         classifiedRole = analysisResult['role'];
//       } else {
//         summary = "No text extracted from document.";
//         classifiedRole = "N/A";
//       }

//       // 3. Save everything to Firestore
//       final user = FirebaseAuth.instance.currentUser;
//       if (user != null) {
//         final docRef = await FirebaseFirestore.instance
//             .collection('users')
//             .doc(user.uid)
//             .collection('documents')
//             .add({
//           "filename": fileName,
//           "url": uploadedFileURL,
//           "uploadedAt": FieldValue.serverTimestamp(),
//           "uploadedBy": user.uid,
//           "summary": summary,
//           "role": classifiedRole,
//         });

//         final newDocId = docRef.id;

//         // 4. Navigate directly to the details screen
//         if (context.mounted) {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => ReviewerDocumentscreen(
//                 uid: user.uid,
//                 docId: newDocId,
//                 title: fileName,
//                 url: uploadedFileURL ?? "",
//               ),
//             ),
//           );
//         }
//       }

//       isLoading = false;
//       notifyListeners();
//     } catch (e) {
//       isLoading = false;
//       notifyListeners();
//       debugPrint("Error during file processing: $e");
//     }
//   }
// }