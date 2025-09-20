import 'package:flutter/material.dart';
import 'package:kmrldb/presentation/pages/screens/dashboard/dashboardscreen.dart';
import 'package:kmrldb/presentation/pages/screens/documentsscreens/documentscrreen.dart';
import 'package:kmrldb/presentation/pages/screens/messages/chatscreen.dart';
import 'package:kmrldb/presentation/pages/screens/profile/profile.dart';
import 'package:kmrldb/presentation/pages/screens/report/report.dart';

class Bottombar extends StatefulWidget {
  const Bottombar({super.key});

  @override
  State<Bottombar> createState() => _BottombarState();
}

class _BottombarState extends State<Bottombar> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardScreen(),
    const DocumentScreen(),
    const ReportPage(),
    const ChatScreen(),
    const Profile(),
    
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        elevation:10,
        type: BottomNavigationBarType.fixed, // prevents shifting
        backgroundColor: Colors.white,
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF3D93F5), // blue shade
        unselectedItemColor: const Color.fromARGB(255, 0, 0, 0),
        showUnselectedLabels: true,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            
            icon: Icon(Icons.dashboard_customize_outlined),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.document_scanner_outlined),
            label: 'Documents',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.report_problem_outlined),
            label: 'Report',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mail_outline),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined),
            label: 'Profile',
          ),
          
        ],
      ),
    );
  }
}
