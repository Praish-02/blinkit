

import 'package:blinkit_clone_app/repository/screens/Onboarding/OnboardingScreen.dart';
import 'package:blinkit_clone_app/repository/widget/uihelper.dart';
import 'package:flutter/material.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
@override
void initState() {
  super.initState();
  Future.delayed(const Duration(seconds: 3), () {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const OnboardingScreen(),
      ),
    );
  });
}
 
@override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F75BC),
              Color(0xFF0B3C5D),
            ],
          ),
        ),
      

        /// Stack allows true center + fixed bottom text
        child: Stack(
          children: [

            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min, // VERY IMPORTANT
                children: [
                
                 SizedBox(
  height: 300, // 👈 control logo size here
  child: Uihelper.CustomImage(
    img: "Gemini_Generated_Image_h4bnk0h4bnk0h4bn-removebg-preview.png",
  ),
),
                  const Text(
                    "Health in Every Click.",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),

            /// BOTTOM TEXT FIXED
            const Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Text(
                    "Medecine • Medical Store • Door step",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Fast • Reliable • Local",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
                    ),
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