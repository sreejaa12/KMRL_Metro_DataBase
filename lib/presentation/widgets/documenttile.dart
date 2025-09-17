import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kmrldb/presentation/pages/screens/documentsscreens/documentdetailsscreen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DocumentTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String url;
  final String docId;
  const DocumentTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.url,
    required this.docId,
  });

  @override
  State<DocumentTile> createState() => _DocumentTileState();
}

class _DocumentTileState extends State<DocumentTile> {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        // Navigate to details on single tap and pass data
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => DocumentDetailsScreen(
                    docId: widget.docId,
                    title: widget.title,
                    url: widget.url,
                    
                  ),
            ),
          );
        },
        // Long press opens the URL (so single tap stays for navigation)
        onLongPress: () async {
          final uri = Uri.parse(widget.url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Could not open file URL")),
            );
          }
        },
        leading: Container(
          decoration: BoxDecoration(
            color: lightenColor(widget.color, 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(widget.icon, color: widget.color),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w600,fontSize:14),
        ),
        subtitle: Text(widget.subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Open file button
            IconButton(
              icon: const Icon(Icons.open_in_new, color: Colors.blue),
              onPressed: () async {
                final uri = Uri.parse(widget.url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Could not open file URL")),
                  );
                }
              },
            ),
            // Delete button
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder:
                      (context) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text("Delete Document"),
                        content: const Text(
                          "Are you sure you want to delete this document?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text(
                              "Delete",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                );

                if (confirm == true) {
                  try {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      // delete from users/{uid}/documents/{docId}
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .collection('documents')
                          .doc(widget.docId)
                          .delete();
                    } else {
                      // fallback: try global documents collection
                      await FirebaseFirestore.instance
                          .collection('documents')
                          .doc(widget.docId)
                          .delete();
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Document deleted")),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Failed to delete: $e")),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Color lightenColor(Color color, [double amount = 0.2]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslLight = hsl.withLightness(
      (hsl.lightness + amount).clamp(0.0, 1.0),
    );
    return hslLight.toColor();
  }
}
