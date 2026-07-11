import 'dart:async';
import 'package:blinkit_clone_app/repository/screens/HomeScreen/HomeScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends State<EmailVerificationScreen> {

  bool isVerified = false;
  bool canResendEmail = false;
  Timer? timer;
  Timer? resendTimer;
  int resendCooldown = 30;

  @override
  void initState() {
    super.initState();

    isVerified = FirebaseAuth.instance.currentUser!.emailVerified;

    if (!isVerified) {
      timer = Timer.periodic(
        const Duration(seconds: 3),
        (_) => checkEmailVerified(),
      );
    }

    startResendCooldown();
  }

  Future<void> checkEmailVerified() async {
    await FirebaseAuth.instance.currentUser!.reload();
    setState(() {
      isVerified =
          FirebaseAuth.instance.currentUser!.emailVerified;
    });

    if (isVerified) {
      timer?.cancel();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
         builder: (_) => const HomeScreen(),
          ),
        );
      
    }
  }

  void startResendCooldown() {
    setState(() {
      canResendEmail = false;
      resendCooldown = 30;
    });

    resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        resendCooldown--;
      });

      if (resendCooldown == 0) {
        timer.cancel();
        setState(() {
          canResendEmail = true;
        });
      }
    });
  }

  Future<void> resendVerificationEmail() async {
    try {
      await FirebaseAuth.instance.currentUser!
          .sendEmailVerification();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification email resent")),
      );

      startResendCooldown();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to resend email")),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    resendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: isVerified
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.email,
                      size: 80, color: Colors.green),
                  const SizedBox(height: 20),
                  const Text(
                    "Verification email sent.\nPlease check your inbox.",
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed:
                        canResendEmail ? resendVerificationEmail : null,
                    child: Text(
                      canResendEmail
                          ? "Resend Email"
                          : "Resend in $resendCooldown s",
                    ),
                  ),
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                ],
              ),
      ),
    );
  }
}