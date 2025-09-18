import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kmrldb/data/pagecheck.dart';
import 'package:kmrldb/presentation/widgets/bottombar.dart';
import 'package:lottie/lottie.dart';

class Splashscreen extends StatelessWidget {
  const Splashscreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      splash: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animations/metrorail.json',
            height: 180,
          ),
          const SizedBox(height: 25),
          Text(
            'KMRL DocHub',
            style: GoogleFonts.ptSans(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: const [
                Shadow(
                  blurRadius: 6.0,
                  color: Colors.black38,
                  offset: Offset(1.5, 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height:6),
          Text(
            'Powered by KMRL',
            style: GoogleFonts.ptSans(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
      duration: 1500,
      splashIconSize: 300,
      backgroundColor: const Color.fromARGB(255, 30, 100, 180),
      nextScreen: const AuthWrapper(),
      splashTransition: SplashTransition.fadeTransition,
      animationDuration: const Duration(milliseconds: 1200),
    );
  }
}
