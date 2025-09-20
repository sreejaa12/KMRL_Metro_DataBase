import 'package:flutter/material.dart';
import 'package:kmrldb/presentation/widgets/appbar.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final Map<String, List<String>> departmentDesignations = {
    "Operations Department": [
      "Station Controller / Station Master",
      "Train Operator (Loco Pilot)",
      "Duty Officer",
      "Traffic Controller",
      "Operations Manager",
    ],
    "Engineering & Maintenance": [
      "Junior Engineer",
      "Senior Engineer",
      "Maintenance Supervisor",
      "Technician",
      "Chief Engineer",
    ],
    "Rolling Stock (Trains)": [
      "Rolling Stock Engineer",
      "Depot Manager",
      "Maintenance Supervisor",
      "Technician (Mechanical/Electrical)",
      "Rolling Stock Head",
    ],
    "Signaling & Electrical (S&T / E&M)": [
      "Signal Engineer",
      "Electrical Engineer",
      "Junior Engineer",
      "Technician",
      "Section Head",
    ],
    "Procurement & Stores ": [
      "Store Officer",
      "Procurement Officer",
      "Vendor Manager",
      "Inventory Clerk",
      "Procurement Head",
    ],
    "Finance Department": [
      "Accounts Officer",
      "Finance Manager",
      "Internal Auditor",
      "Budget Officer",
      "Chief Finance Officer",
    ],
    "Human Resources (HR)": [
      "HR Executive",
      "Training Officer",
      "Shift Scheduler",
      "HR Manager",
      "Chief HR Officer",
    ],
    "Legal & Compliance": [
      "Legal Advisor",
      "Compliance Officer",
      "Contract Manager",
      "Law Officer",
      "Head of Legal",
    ],
    "Safety Department": [
      "Safety Officer",
      "Safety Auditor",
      "Emergency Response Coordinator",
      "Incident Investigator",
      "Chief Safety Manager",
    ],
    "Environmental & CSR": [
      "Environmental Officer",
      "CSR Coordinator",
      "Sustainability Manager",
      "Environmental Analyst",
      "Head of CSR",
    ],
    "Executive / Board of Directors": [
      "Board Member",
      "Director ",
      "Managing Director (MD)",
      "General Manager (GM)",
      "Executive Assistant",
    ],
  };

  String? selectedDepartment;
  String? selectedDesignation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppbarCustom(),
      body: Column(
        children: [
          // Department dropdown
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: DropdownButtonFormField<String>(
               dropdownColor:Colors.white,
              value: selectedDepartment,
              decoration: const InputDecoration(
                border: InputBorder.none,
                labelText: "Select Department",
              ),
              icon: const Icon(Icons.arrow_drop_down_circle, color: Colors.blue),
              style: const TextStyle(color: Colors.black, fontSize: 16),
              items: departmentDesignations.keys.map((dept) {
                return DropdownMenuItem(
                  value: dept,
                  child: Text(dept),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedDepartment = value;
                  selectedDesignation = null; // reset designation
                });
              },
            ),
          ),

          // Designation dropdown
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: DropdownButtonFormField<String>(
              dropdownColor:Colors.white,
              value: selectedDesignation,
              decoration: const InputDecoration(
                border: InputBorder.none,
                labelText: "Select Designation",
              ),
              icon: const Icon(Icons.arrow_drop_down_circle, color: Colors.green),
              style: const TextStyle(color: Colors.black, fontSize: 16),
              items: (selectedDepartment != null)
                  ? departmentDesignations[selectedDepartment]!
                      .map((designation) {
                      return DropdownMenuItem(
                        value: designation,
                        child: Text(designation),
                      );
                    }).toList()
                  : [],
              onChanged: (value) {
                setState(() {
                  selectedDesignation = value;
                });
              },
            ),
          ),

          // Messages
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12.0),
              children: [
                _buildMessage(
                  sender: "Operations Manager",
                  time: "9:00 AM",
                  message:
                      "please review the updated safety protocols for the new train line.this include emergency produces and operational guidelines",
                  isMe: false,
                  avatarColor: Colors.blue,
                ),
                _buildMessage(
                  sender: "Safety Officer",
                  time: "10:00 AM",
                  message:
                      "Received and reviewing now, Will provide feedback by EOD",
                  isMe: true,
                  avatarColor: Colors.orange,
                ),
                _buildMessage(
                  sender: "Operations Manager",
                  time: "11:00 AM",
                  message:
                      "Great thanks, let me know if you have any questions",
                  isMe: false,
                  avatarColor: Colors.blue,
                ),
              ],
            ),
          ),

          // Input box
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 6.0,
              ),
              color: Colors.white,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: Colors.blue,
                    ),
                    onPressed: () {},
                  ),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Type a message",
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 15,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.blue),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage({
    required String sender,
    required String time,
    required String message,
    required bool isMe,
    required Color avatarColor,
  }) {
    return Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          "$sender   $time",
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe)
              CircleAvatar(
                backgroundColor: avatarColor,
                child: const Icon(Icons.person, color: Colors.white),
              ),
            const SizedBox(width: 6),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 14,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isMe ? Colors.blue[200] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(message, style: const TextStyle(fontSize: 14)),
              ),
            ),
            if (isMe)
              CircleAvatar(
                backgroundColor: avatarColor,
                child: const Icon(Icons.person, color: Colors.white),
              ),
          ],
        ),
      ],
    );
  }
}
