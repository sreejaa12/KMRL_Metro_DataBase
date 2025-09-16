import 'package:flutter/material.dart';

class Directivesscreen extends StatefulWidget {
  const Directivesscreen({super.key});

  @override
  State<Directivesscreen> createState() => _DirectivesscreenState();
}

class _DirectivesscreenState extends State<Directivesscreen> {
  final List<String> departments = [
    "Operations Department",
    "Engineering & Maintenance",
    "Rolling Stock (Trains)",
    "Signaling & Electrical (S&T / E&M)",
    "Procurement & Stores (Materials Management)",
    "Finance Department",
    "Human Resources (HR)",
    "Legal & Compliance",
    "Safety Department",
    "Environmental & CSR",
    "Executive / Board of Directors",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Directives'),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: ListView.builder(
        itemCount: departments.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical:2.0),
            child: SizedBox(
              height: 80,
              child: Card(
                elevation: 3,
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.folder, color: Colors.blue),
                  title: Text(
                    departments[index],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // TODO: Navigate to sub-roles screen
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
