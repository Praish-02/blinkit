import 'package:blinkit_clone_app/repository/screens/Login/LoginScreen.dart';
import 'package:blinkit_clone_app/repository/screens/Phone/PhoneScreen.dart';
import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {

  final PageController _controller = PageController();
  int currentIndex = 0;

  final List<Map<String, String>> onboardingData = [
    {
      "image": "assets/images/Gemini_Generated_Image_vx3xhyvx3xhyvx3x.png",
      "title": "Quality medicines and healthcare essentials at your fingertips."
    },
    {
      "image": "assets/images/Gemini_Generated_Image_lq8nmlq8nmlq8nml.png",
      "title": "Easy Service booking & Trust"
    },
    {
      "image": "assets/images/Gemini_Generated_Image_p37ym1p37ym1p37y.png",
      "title": "Simple ordering process with reliable doorstep service."
    },
  ];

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
        child: Stack(
        
          children: [
        
            /// PAGE VIEW
            PageView.builder(
              controller: _controller,
              itemCount: onboardingData.length,
              onPageChanged: (index) {
                setState(() {
                  currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
        
                      /// IMAGE
                      CircleAvatar(
                        radius: 120,
                        backgroundImage:
                            AssetImage(onboardingData[index]["image"]!),
                      ),
        
                      const SizedBox(height: 40),
        
                      /// TITLE
                      Text(
                        onboardingData[index]["title"]!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyanAccent
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        
            /// DOT INDICATOR + BUTTON
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  onboardingData.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: currentIndex == index ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: currentIndex == index
                          ? Color(0xFF0F75BC)
                :Color(0xFF0B3C5D),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
        
            /// NEXT BUTTON
            Positioned(
              bottom: 30,
              right: 20,
              child: FloatingActionButton(
                backgroundColor: Colors.blue,
                onPressed: () {
                  if (currentIndex == onboardingData.length - 1) {
                     Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginScreen(),
            ),
          );
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.ease,
                    );
                  }
                },
          child: const Icon(Icons.arrow_forward),
        
              ),
            ),
          ],
        ),
      ),
    );
  }
}
