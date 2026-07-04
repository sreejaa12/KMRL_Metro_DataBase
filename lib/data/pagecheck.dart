import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kmrldb/presentation/pages/logins/loginpage.dart';
import 'package:kmrldb/presentation/pages/logins/biometric_auth_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text("Something went wrong!")),
          );
        } else if (snapshot.hasData) {
          // User is logged in → show biometric auth screen
          return const BiometricAuthScreen();
        } else {
          return const Loginpage();
        }
      },
    );
  }
}
