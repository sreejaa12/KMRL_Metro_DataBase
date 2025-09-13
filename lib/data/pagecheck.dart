import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kmrldb/presentation/pages/logins/loginpage.dart';
import 'package:kmrldb/presentation/widgets/bottombar.dart';
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasData) {
         
          return const Bottombar();
        } else {
          
          return const Loginpage();
        }
      },
    );
  }
}
// await FirebaseAuth.instance.signOut();

