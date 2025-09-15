import 'package:flutter/material.dart';
import 'package:kmrldb/data/file_upload.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../widgets/documenttile.dart';

class DocumentScreen extends StatelessWidget {
  const DocumentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            Image.asset("assets/images/metrologo.png", height: 30),
            const SizedBox(width: 8),
            const Text(
              "KMRL Connect",
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: Colors.black),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Search bar (not functional yet)
            TextField(
              decoration: InputDecoration(
                hintText: "Search Documents",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            /// Upload Section
            Text(
              "Upload Documents",
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            Consumer<FileUploadProvider>(
              builder: (context, provider, _) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.blue.shade50,
                        radius: 28,
                        child: const Icon(
                          Icons.upload_file,
                          color: Colors.blue,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Tap the button to upload\ndocuments from your device",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      provider.isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                            onPressed: () {
                              provider.pickAndStoreFileLink();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text(
                              "Select files to upload",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      if (provider.uploadedFileURL != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          "Uploaded: ${provider.uploadedFileURL}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            /// All Documents Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "All Documents",
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.filter_list,
                    size: 18,
                    color: Colors.black,
                  ),
                  label: Text(
                    "Filter",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            /// Documents List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance
                        .collection('documents')
                        .orderBy('uploadedAt', descending: true)
                        .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text("No documents uploaded yet."),
                    );
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final timestamp =
                          (doc['uploadedAt'] as Timestamp).toDate();
                      final timeAgo = timeago.format(timestamp);

                      return DocumentTile(
                        title: doc['filename'],
                        subtitle: "uploaded $timeAgo",
                        color: Colors.blue,
                        icon: Icons.insert_drive_file,
                        url: doc['url'],
                        docId: doc.id,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class DocumentTile extends StatelessWidget {
//   final String title;
//   final String subtitle;
//   final IconData icon;
//   final Color color;
//   final String url;
//   final String docId; 
//   const DocumentTile({
//     super.key,
//     required this.title,
//     required this.subtitle,
//     required this.icon,
//     required this.color,
//     required this.url,
//     required this.docId,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       color: Colors.white,
//       elevation: 5,
//       margin: const EdgeInsets.symmetric(vertical: 6),
//       child: ListTile(
//         onTap: () async {
//           if (await canLaunchUrl(Uri.parse(url))) {
//             await launchUrl(Uri.parse(url));
//           } else {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Could not open file URL")),
//             );
//           }
//         },
//         leading: Container(
//           decoration: BoxDecoration(
//             color: lightenColor(color, 0.3),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           padding: const EdgeInsets.all(8),
//           child: Icon(icon, color: color),
//         ),
//         title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
//         subtitle: Text(subtitle),
//         trailing: IconButton(
//           icon: const Icon(Icons.delete, color: Colors.red),
//           onPressed: () async {
           
//             final confirm = await showDialog<bool>(
//               context: context,
//               builder:
//                   (context) => AlertDialog(
//                     backgroundColor:Colors.white,
//                     title: const Text("Delete Document"),
//                     content: const Text(
//                       "Are you sure you want to delete this document?",
//                     ),
//                     actions: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, false),
//                         child: const Text("Cancel"),
//                       ),
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, true),
//                         child: const Text(
//                           "Delete",
//                           style: TextStyle(color: Colors.red),
//                         ),
//                       ),
//                     ],
//                   ),
//             );

//             if (confirm == true) {
//               try {
//                 // Delete from Firestore
//                 await FirebaseFirestore.instance
//                     .collection('documents')
//                     .doc(docId)
//                     .delete();
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text("Document deleted")),
//                 );
//               } catch (e) {
//                 ScaffoldMessenger.of(
//                   context,
//                 ).showSnackBar(SnackBar(content: Text("Failed to delete: $e")));
//               }
//             }
//           },
//         ),
//       ),
//     );
//   }

//   Color lightenColor(Color color, [double amount = 0.2]) {
//     assert(amount >= 0 && amount <= 1);
//     final hsl = HSLColor.fromColor(color);
//     final hslLight = hsl.withLightness(
//       (hsl.lightness + amount).clamp(0.0, 1.0),
//     );
//     return hslLight.toColor();
//   }
// }
