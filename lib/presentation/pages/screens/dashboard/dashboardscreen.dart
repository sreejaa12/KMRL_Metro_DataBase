import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kmrldb/presentation/pages/screens/dashboard/directivesscreen.dart';
import 'package:kmrldb/presentation/pages/screens/dashboard/reveiverdocuments_screen.dart';
import 'package:kmrldb/presentation/widgets/appbar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppbarCustom(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Welcome Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Welcome, Employee",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Your Document Hub Dashboard",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage(
                        "assets/images/kochimetro.jpg",
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Stats row (hardcoded for now)
              Row(
                children: [
                  _buildStatCard(
                    "Awaiting Review",
                    "5",
                    Icons.hourglass_bottom,
                    Colors.red,
                    Colors.red[100]!,
                  ),
                  _buildStatCard(
                    "Approved",
                    "23",
                    Icons.check_circle,
                    Colors.green,
                    Colors.green[100]!,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (ctx) => const Directivesscreen()),
                      );
                    },
                    child: _buildStatCard(
                      "New Directives",
                      "12",
                      Icons.task_alt,
                      Colors.blue,
                      Colors.blue[100]!,
                    ),
                  ),
                  _buildStatCard(
                    "Action Required",
                    "8",
                    Icons.pending_actions_outlined,
                    const Color.fromARGB(255, 210, 198, 91),
                    Colors.yellow[100]!,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Priority Documents header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    "Received Documents",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Tap to View",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Firestore documents list
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
                builder: (context, profileSnap) {
                  if (profileSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!profileSnap.hasData || !profileSnap.data!.exists) {
                    return const Text('No profile found');
                  }

                  final profile = profileSnap.data!.data() as Map<String, dynamic>;
                  final myDesignation = (profile['designation'] as String?)?.trim() ?? '';

                  final Stream<QuerySnapshot> docsStream = (myDesignation.isNotEmpty && myDesignation.toLowerCase() != 'pending')
                      ? FirebaseFirestore.instance
                          .collectionGroup('documents')
                          .where('designation', isEqualTo: myDesignation)
                          .orderBy('uploadedAt', descending: true)
                          .snapshots()
                      : FirebaseFirestore.instance
                          .collection('users')
                          .doc(uid)
                          .collection('documents')
                          .orderBy('uploadedAt', descending: true)
                          .snapshots();

                  return StreamBuilder<QuerySnapshot>(
                    stream: docsStream,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Text("No documents found");
                      }

                      final docs = snapshot.data!.docs;

                      return Column(
                        children: docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final title = data["filename"] ?? "Untitled";
                          final summary = data["summary"] ?? "No summary yet...";
                          final role = data["designation"] ?? data["role"] ?? "Unassigned";

                          String uploaderUid = uid;
                          try {
                            final parent = doc.reference.parent.parent;
                            if (parent != null) uploaderUid = parent.id;
                          } catch (_) {}

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReviewerDocumentscreen(
                                    title: title,
                                    aitext: summary,
                                    url: data["url"],
                                    uid: uploaderUid,
                                    docId: doc.id,
                                  ),
                                ),
                              );
                            },
                            child: _buildDocumentCard(
                              title,
                              summary.length > 40
                                  ? "${summary.substring(0, 40)}..."
                                  : summary,
                              role,
                              Colors.blue[100]!,
                              Colors.blue,
                            ),
                          );
                        }).toList(),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String count,
    IconData icon,
    Color iconColor,
    Color iconBgColor,
  ) {
    return SizedBox(
      height: 150,
      width: 180,
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: iconColor, size: 30),
              ),
              const SizedBox(height: 10),
              Text(
                count,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentCard(
    String title,
    String subtitle,
    String priority,
    Color bgColor,
    Color priorityColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.description, color: priorityColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: priorityColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              priority,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: priorityColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
