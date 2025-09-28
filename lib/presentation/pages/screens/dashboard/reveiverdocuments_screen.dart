import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:translator/translator.dart';

class ReviewerDocumentscreen extends StatefulWidget {
  final String uid;
  final String docId;
  final String title;
  final String url;
  final String aitext;

  const ReviewerDocumentscreen({
    super.key,
    required this.uid,
    required this.docId,
    required this.title,
    required this.url,
    required this.aitext,
  });

  @override
  State<ReviewerDocumentscreen> createState() => _ReviewerDocumentscreenState();
}

class _ReviewerDocumentscreenState extends State<ReviewerDocumentscreen> {
  bool _loadingApprove = false;
  bool _loadingDelete = false;
  bool _loadingPending = false;
  String _selectedLanguage = "English";

  // New state variables for translation
  String _originalSummary = "";
  String? _translatedSummary;
  bool _isTranslating = false;

  // Translation function
  Future<void> _performTranslation() async {
    if (_originalSummary.isEmpty ||
        _originalSummary == "AI summary is being generated...") {
      return; // Don't translate placeholder text
    }

    setState(() => _isTranslating = true);
    try {
      final translator = GoogleTranslator();
      final translation =
          await translator.translate(_originalSummary, from: 'en', to: 'ml');
      if (mounted) {
        setState(() {
          _translatedSummary = translation.text;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _translatedSummary = "Translation failed.");
      }
    } finally {
      if (mounted) setState(() => _isTranslating = false);
    }
  }

  Future<void> _approveDocument() async {
    setState(() => _loadingApprove = true);
    try {
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .collection('documents')
          .doc(widget.docId);

      await docRef.update({
        'approved': true,
        'status': 'approved',
        'approvedAt': FieldValue.serverTimestamp(),
        'actionRequired': false,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document approved')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to approve: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingApprove = false);
    }
  }

  Future<void> _deleteDocument() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm delete'),
        content: const Text('Delete this document only from your inbox?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _loadingDelete = true);
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .collection('documents')
          .doc(widget.docId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document deleted from your inbox')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingDelete = false);
    }
  }

  Future<void> _markPending() async {
    setState(() => _loadingPending = true);
    try {
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .collection('documents')
          .doc(widget.docId);

      await docRef.update({
        'status': 'pending',
        'approved': false,
        'actionRequired': true,
        'pendingAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Marked as pending')));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _loadingPending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _loadingDelete ? null : _deleteDocument,
            tooltip: 'Delete (only from your inbox)',
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(widget.uid)
            .collection("documents")
            .doc(widget.docId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("No document found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final summary = (data["summary"] as String?) ??
              widget.aitext ??
              "AI summary is being generated...";
          final role = (data["designation"] as String?) ?? "Unassigned";
          final bool isApproved =
              (data['approved'] == true) || (data['status'] == 'approved');

          // Update original summary and handle re-translation if needed
          if (summary != _originalSummary) {
            _originalSummary = summary;
            _translatedSummary = null; // Reset translation
            if (_selectedLanguage == 'Malayalam') {
              WidgetsBinding.instance
                  .addPostFrameCallback((_) => _performTranslation());
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title & meta
                Text(widget.title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text("Role: $role",
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey)),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Text("High priority",
                          style: TextStyle(color: Colors.red, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text("Document ID: ${widget.docId}",
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                // View button
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      final uri = Uri.tryParse(widget.url);
                      if (uri != null && await canLaunchUrl(uri)) {
                        await launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Could not open document")));
                      }
                    },
                    icon: const Icon(Icons.remove_red_eye, color: Colors.white),
                    label: const Text("View Document",
                        style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 20),

                // Insights + Language Selector Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome, color: Colors.blue),
                        SizedBox(width: 6),
                        Text(
                          "Insights",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    // Language Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedLanguage,
                          icon: const Icon(Icons.arrow_drop_down,
                              size: 18, color: Colors.black),
                          items: const [
                            DropdownMenuItem(
                              value: "English",
                              child: Row(
                                children: [
                                  Icon(Icons.language,
                                      size: 18, color: Colors.black),
                                  SizedBox(width: 6),
                                  Text("English"),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: "Malayalam",
                              child: Row(
                                children: [
                                  Icon(Icons.language,
                                      size: 18, color: Colors.black),
                                  SizedBox(width: 6),
                                  Text("Malayalam"),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null || value == _selectedLanguage)
                              return;
                            setState(() {
                              _selectedLanguage = value;
                              if (value == 'Malayalam' &&
                                  _translatedSummary == null) {
                                _performTranslation();
                              }
                            });
                          },
                          dropdownColor: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('AI Summary',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                // Modified Container to show translation
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 38, 210, 204),
                      borderRadius: BorderRadius.circular(8)),
                  child: _isTranslating
                      ? const Center(
                          child:
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0,)
                              )
                        )
                      : Text(
                          _selectedLanguage == 'Malayalam'
                              ? (_translatedSummary ?? _originalSummary)
                              : _originalSummary,
                          style: const TextStyle(fontSize: 13),
                        ),
                ),
                const SizedBox(height: 16),

                // Actions
                const Text("Actions",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isApproved ? Colors.grey : Colors.green,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed:
                            isApproved || _loadingApprove ? null : _approveDocument,
                        icon:
                            const Icon(Icons.check_circle, color: Colors.white),
                        label: _loadingApprove
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text("Approve",
                                style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Forward not implemented')));
                        },
                        icon: const Icon(Icons.send, color: Colors.white),
                        label: const Text("Forward",
                            style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade200,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _loadingPending ? null : _markPending,
                        icon: _loadingPending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2))
                            : const Icon(Icons.access_time,
                                color: Colors.black),
                        label: const Text("Mark Pending",
                            style: TextStyle(color: Colors.black)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade300,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Add note not implemented')));
                        },
                        icon:
                            const Icon(Icons.note_add, color: Colors.black),
                        label: const Text("Add Note",
                            style: TextStyle(color: Colors.black)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Feedback & Notes (static placeholders)
                const Text("Feedback & Notes",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Icon(Icons.person, color: Colors.white)),
                  title: const Text("Sender Name"),
                  subtitle:
                      const Text("Document sent for review and approval"),
                  trailing: const Text("10:06 AM",
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                ),
                ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: Colors.orange,
                      child: Icon(Icons.person, color: Colors.white)),
                  title: const Text("Recipient Name"),
                  subtitle: const Text("Received and under Review"),
                  trailing: const Text("11:00 AM",
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                ),

                const SizedBox(height: 20),

                // Reply box
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Reply or add Classification",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Send not implemented')));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.all(14)),
                      child: const Text("Send",
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}