import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart'; // added

class DocumentDetailsScreen extends StatelessWidget {
  final String docId;
  final String title;
  final String url;
  final String extractedText;
  // new field to hold extracted text

  const DocumentDetailsScreen({
    super.key,
    required this.docId,
    required this.title,
    required this.url,
    this.extractedText = "",
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final Stream<DocumentSnapshot> docStream =
        (user != null)
            ? FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .collection('documents')
                .doc(docId)
                .snapshots()
            : FirebaseFirestore.instance
                .collection('documents')
                .doc(docId)
                .snapshots();

    return StreamBuilder<DocumentSnapshot>(
      stream: docStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            body: Center(child: Text('Document not found')),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;

        // uploadedAt may be a Timestamp (from serverTimestamp), a DateTime, or absent.
        final dynamic uploadedAtValue = data['uploadedAt'];
        DateTime uploadedAt;
        if (uploadedAtValue is Timestamp) {
          uploadedAt = uploadedAtValue.toDate();
        } else if (uploadedAtValue is DateTime) {
          uploadedAt = uploadedAtValue;
        } else {
          uploadedAt = DateTime.now();
        }

        String exactDate =
            "${uploadedAt.year}-${uploadedAt.month.toString().padLeft(2, '0')}-${uploadedAt.day.toString().padLeft(2, '0')}";
        String timeAgo = timeago.format(uploadedAt);
        final summary =
            (data['summary'] as String?) ?? 'AI summary is being generated...';
        final designationRaw = (data['designation'] as String?) ?? '';
        final designation =
            designationRaw.isNotEmpty &&
                    designationRaw.toLowerCase() != 'pending'
                ? designationRaw
                : '';

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              "Document Details",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title, // using passed title
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Row(
                      children: [
                        Text(
                          "Send to: ${designation.isNotEmpty ? designation : 'pending.....'}",
                          style: const TextStyle(
                            fontSize: 18,
                            color: Color.fromARGB(255, 37, 37, 37),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (designation.isEmpty)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    const SizedBox(width: 30),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "High priority",
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      "ID: $docId ",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Uploaded: $exactDate",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Text(
                  " ($timeAgo)",
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color.fromARGB(255, 73, 73, 73),
                  ),
                ),
                const SizedBox(height: 16),

                // ($timeAgo)
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      final uri = Uri.parse(url);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Could not open document"),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.remove_red_eye, color: Colors.white),
                    label: const Text(
                      "View Document",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Insights
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome, color: Colors.blue),
                        SizedBox(width: 6),
                        Text(
                          "AI Summary",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.yellow.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        (data['designation'] as String?)?.isNotEmpty == true
                            ? (data['designation'] as String)
                            : 'Pending',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 8),
                // AI summary (from Firestore)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 96, 184, 204),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Summary',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        summary,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Deadline: 2024-08-15",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text("Assigned Actions: Review, Approve"),
                const Text("Keywords: Metro, Safety, Compliance"),
                const SizedBox(height: 20),

                // Tracking & Actions
                const Text(
                  "Tracking & Actions",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text("Document Progress"),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: 0.5,
                  backgroundColor: Colors.grey.shade200,
                  color: Colors.blue,
                  minHeight: 6,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.edit, color: Colors.black),
                        label: const Text("Edit / Update"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.refresh, color: Colors.black),
                        label: const Text("Resend"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade100,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {},
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text(
                      "Withdraw Document",
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Feedback & Notes
                const Text(
                  "Feedback & Notes",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: const Text("Sender Name"),
                  subtitle: const Text("Document send for review and approval"),
                  trailing: const Text(
                    "10:00 AM",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: const Text("Recipient Name"),
                  subtitle: const Text("Received and under Review"),
                  trailing: const Text(
                    "11:00 AM",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 20),

                // Reply Box
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Reply or add Classification",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(14),
                      ),
                      child: const Text("Send"),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
