import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../widgets/documenttile.dart';

class SearchDocumentsScreen extends StatefulWidget {
  const SearchDocumentsScreen({super.key});

  @override
  State<SearchDocumentsScreen> createState() => _SearchDocumentsScreenState();
}

class _SearchDocumentsScreenState extends State<SearchDocumentsScreen> {
  final TextEditingController _controller = TextEditingController();
  String query = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final q = _controller.text.trim();
      if (q != query) setState(() => query = q);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Search Documents')),
        body: const Center(child: Text('Please sign in to search documents')),
      );
    }

    final stream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('documents')
        .orderBy('uploadedAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search documents by filename',
            border: InputBorder.none,
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => _controller.clear(),
                  )
                : null,
          ),
          textInputAction: TextInputAction.search,
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;

         
          final results = query.isEmpty
              ? docs
              : docs.where((d) {
                  final fn = (d['filename'] ?? '').toString().toLowerCase();
                  return fn.contains(query.toLowerCase());
                }).toList();

          if (results.isEmpty) {
            return Center(child: Text(query.isEmpty ? 'No documents uploaded.' : 'No results for "$query"'));
          }

          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, i) {
              final doc = results[i];
              final data = (doc.data() as Map<String, dynamic>?) ?? {};

          
              final uploadedAtRaw = data['uploadedAt'];
              DateTime uploadedAt;
              if (uploadedAtRaw == null) {
                uploadedAt = DateTime.now();
              } else if (uploadedAtRaw is Timestamp) {
                uploadedAt = uploadedAtRaw.toDate();
              } else if (uploadedAtRaw is DateTime) {
                uploadedAt = uploadedAtRaw;
              } else if (uploadedAtRaw is int) {
                uploadedAt = DateTime.fromMillisecondsSinceEpoch(uploadedAtRaw);
              } else {
                uploadedAt = DateTime.tryParse(uploadedAtRaw.toString()) ?? DateTime.now();
              }

              final timeAgo = timeago.format(uploadedAt);

              return DocumentTile(
                title: data['filename'] ?? 'Untitled',
                subtitle: 'uploaded $timeAgo',
                color: Colors.blue,
                icon: Icons.insert_drive_file,
                url: data['url'] ?? '',
                docId: doc.id,
              );
            },
          );
        },
      ),
    );
  }
}