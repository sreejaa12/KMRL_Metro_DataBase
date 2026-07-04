import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kmrldb/presentation/pages/logins/loginpage.dart';
import 'package:kmrldb/presentation/widgets/bottombar.dart';
import 'package:local_auth/local_auth.dart';

class BiometricAuthScreen extends StatefulWidget {
  const BiometricAuthScreen({super.key});

  @override
  State<BiometricAuthScreen> createState() => _BiometricAuthScreenState();
}

class _BiometricAuthScreenState extends State<BiometricAuthScreen>
    with SingleTickerProviderStateMixin {
  final LocalAuthentication _auth = LocalAuthentication();
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  bool _isAuthenticating = false;
  String _statusMessage = 'Verifying your identity…';

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Trigger authentication as soon as the screen is ready
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    setState(() {
      _isAuthenticating = true;
      _statusMessage = 'Verifying your identity…';
    });

    bool authenticated = false;
    try {
      // Check if device supports biometrics at all
      final bool canCheck = await _auth.canCheckBiometrics;
      final bool isDeviceSupported = await _auth.isDeviceSupported();

      if (!canCheck && !isDeviceSupported) {
        // No biometrics on device — let user in directly
        if (mounted) _navigateToApp();
        return;
      }

      authenticated = await _auth.authenticate(
        localizedReason: 'Scan your fingerprint or face to open KMRL DocHub',
        options: const AuthenticationOptions(
          stickyAuth: true,
          useErrorDialogs: true,
          biometricOnly: false, // allow PIN/pattern as fallback
        ),
      );
    } on PlatformException catch (e) {
      debugPrint('Biometric error: $e');
      // If error is "not enrolled" or "not available", skip biometrics
      if (e.code == 'NotEnrolled' ||
          e.code == 'NotAvailable' ||
          e.code == 'PasscodeNotSet') {
        if (mounted) _navigateToApp();
        return;
      }
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
          _statusMessage = 'Authentication failed. Try again.';
        });
      }
      return;
    }

    if (!mounted) return;

    if (authenticated) {
      _navigateToApp();
    } else {
      setState(() {
        _isAuthenticating = false;
        _statusMessage = 'Authentication failed. Try again.';
      });
    }
  }

  void _navigateToApp() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const Bottombar()),
    );
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const Loginpage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D2E5E), Color(0xFF1E64B4), Color(0xFF3D93F5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Image.asset(
                    'assets/images/metrologo.png',
                    height: 70,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.train,
                      size: 70,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'KMRL DocHub',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    'Secure Document Management',
                    style: GoogleFonts.poppins(
                      color: Colors.white60,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 60),

                  // Animated fingerprint icon
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.fingerprint,
                        size: 60,
                        color: _isAuthenticating
                            ? Colors.white
                            : Colors.white54,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Retry button (shown when not currently authenticating)
                  if (!_isAuthenticating)
                    ElevatedButton.icon(
                      onPressed: _authenticate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1E64B4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.fingerprint),
                      label: Text(
                        'Try Again',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Use password instead
                  TextButton(
                    onPressed: _goToLogin,
                    child: Text(
                      'Use Password Instead',
                      style: GoogleFonts.poppins(
                        color: Colors.white54,
                        fontSize: 13,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
