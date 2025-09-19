import 'package:flutter/material.dart';

class FilesScreen extends StatelessWidget {
  final String department;
  final List<String> files;

  const FilesScreen({
    super.key,
    required this.department,
    required this.files,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(department),
        backgroundColor: Colors.blue,
      ),
      body: ListView.builder(
        itemCount: files.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: const Icon(Icons.insert_drive_file, color: Colors.grey),
              title: Text(
                files[index],
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              onTap: () {
                // TODO: Open file preview or details
              },
            ),
          );
        },
      ),
    );
  }
}
