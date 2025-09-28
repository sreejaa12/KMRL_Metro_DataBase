import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kmrldb/presentation/widgets/bottombar.dart';
import 'package:local_auth/local_auth.dart';

class BiometricAuthScreen extends StatefulWidget {
  const BiometricAuthScreen({super.key});

  @override
  State<BiometricAuthScreen> createState() => _BiometricAuthScreenState();
}

class _BiometricAuthScreenState extends State<BiometricAuthScreen> {
  final LocalAuthentication auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    // Trigger authentication as soon as the screen is built.
    _authenticate();
  }

  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Scan your fingerprint or face to open KMRL DocHub',
        options: const AuthenticationOptions(
          stickyAuth: true, // Keep prompt open until success/failure
          useErrorDialogs: true, // Show system dialogs for errors
        ),
      );
    } on PlatformException catch (e) {
      // This can happen if the user has no biometrics enrolled.
      // The useErrorDialogs: true option often handles this, but we can log it.
      debugPrint('Biometric authentication error: $e');
      // Exit the app if there's an unhandled platform error.
      SystemNavigator.pop();
      return;
    }

    if (!mounted) return;

    if (authenticated) {
      // On success, replace this screen with the Bottombar
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const Bottombar()),
      );
    } else {
      // If the user cancels or fails authentication, exit the app.
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Display a loading UI while the biometric prompt is shown
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Waiting for authentication...'),
          ],
        ),
      ),
    );
  }
}
