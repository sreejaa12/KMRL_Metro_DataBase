import 'package:flutter/material.dart';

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
            Image.asset(
              "assets/images/metrologo.png", 
              height: 30,
            ),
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

           
            Text(
              "Upload Documents",
              style: Theme.of(
                context,
              ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold,fontSize:18),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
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
                    style: TextStyle(color: Colors.black54,fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child:  Text("Select files to upload",style:TextStyle(color:const Color.fromARGB(255, 255, 255, 255),fontWeight:FontWeight.bold),),
                  ),
                ],
              ),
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
                  icon: const Icon(Icons.filter_list, size: 18,color:Colors.black,),
                  label:  Text("Filter", style: TextStyle(fontSize: 16,color:Colors.black,fontWeight:FontWeight.w600),)
                ),
              ],
            ),

         
            Expanded(
              child: ListView(
                children: const [
                  DocumentTile(
                    title: "Budget Report Q4",
                    subtitle: "uploaded 2 days ago",
                    color: Colors.blue,
                    icon: Icons.insert_drive_file,
                  ),
                  DocumentTile(
                    title: "Maintainence Schedule",
                    subtitle: "uploaded 5 days ago",
                    color: Colors.green,
                    icon: Icons.calendar_today,
                  ),
                  DocumentTile(
                    title: "Employee Handbook",
                    subtitle: "uploaded 1 week ago",
                    color: Colors.red,
                    icon: Icons.menu_book,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DocumentTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const DocumentTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    // required this.containerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Container(
            
          decoration: BoxDecoration(
           
            color: lightenColor(color, 0.3), 
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.more_vert),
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
