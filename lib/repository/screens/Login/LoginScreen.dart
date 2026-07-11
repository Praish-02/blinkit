import 'dart:ffi';

import 'package:blinkit_clone_app/repository/screens/HomeScreen/HomeScreen.dart';
import 'package:blinkit_clone_app/repository/screens/Phone/PhoneScreen.dart';
import 'package:blinkit_clone_app/repository/screens/SignupScreen/SignupScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;
  bool isGoogleLoading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // =========================
  // EMAIL PASSWORD LOGIN (UPDATED)
  // =========================
  Future<void> signInWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() => isLoading = true);

      UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        if (user.emailVerified) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Login Successful")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const PhoneScreen()),
          );
        } else {
          await user.sendEmailVerification();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  "Email not verified. Verification link sent again."),
            ),
          );

          await _auth.signOut();
        }
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Login Failed")),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // =========================
  // FORGOT PASSWORD
  // =========================
  Future<void> forgotPassword() async {
    if (emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter email first")),
      );
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              "Reset link sent to email (also check spam folder)"),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Something went wrong")),
      );
    }
  }

  // =========================
  // GOOGLE SIGN IN
  // =========================
  Future<void> signInWithGoogle() async {
    setState(() => isGoogleLoading = true);

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser =
          await googleSignIn.signIn();

      if (googleUser == null) {
        setState(() => isGoogleLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance
          .signInWithCredential(credential);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Google Sign In Successful")),
      );

      UserCredential userCredential =
    await _auth.signInWithCredential(credential);

User? user = userCredential.user;

Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (_) => const HomeScreen(),
  ),
);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google Error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => isGoogleLoading = false);
      }
    }
  }

  // =========================
  // UI (UNCHANGED DESIGN)
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1C2D),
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
        child: SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    const Text(
                      "Welcome in Our Medical",
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Sign in to your account",
                      style:
                          TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 30),

                    // EMAIL FIELD
                    TextFormField(
                      controller: emailController,
                      enabled:
                          !isLoading && !isGoogleLoading,
                      style: const TextStyle(
                          color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white10,
                        hintText: "Email Address",
                        hintStyle: const TextStyle(
                            color: Colors.white54),
                        prefixIcon: const Icon(
                            Icons.email_outlined,
                            color: Colors.white70),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty) {
                          return "Enter email";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // PASSWORD FIELD
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      enabled:
                          !isLoading && !isGoogleLoading,
                      style: const TextStyle(
                          color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white10,
                        hintText: "Password",
                        hintStyle: const TextStyle(
                            color: Colors.white54),
                        prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Colors.white70),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.white70,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword =
                                  !obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.length < 6) {
                          return "Minimum 6 characters required";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 10),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed:
                            (isLoading ||
                                    isGoogleLoading)
                                ? null
                                : forgotPassword,
                        child: const Text(
                          "Forgot Password?",
                          style: TextStyle(
                              color: Colors.green),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // SIGN IN BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.green,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                                    12),
                          ),
                        ),
                        onPressed:
                            (isLoading ||
                                    isGoogleLoading)
                                ? null
                                : signInWithEmail,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color:
                                    Colors.white)
                            : const Text("Sign In",
                                style: TextStyle(
                                    fontSize: 16)),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Row(
                      children: const [
                        Expanded(
                            child: Divider(
                                color:
                                    Colors.white30)),
                        Padding(
                          padding:
                              EdgeInsets.symmetric(
                                  horizontal: 10),
                          child: Text(
                              "Or continue with",
                              style: TextStyle(
                                  color: Colors
                                      .white70)),
                        ),
                        Expanded(
                            child: Divider(
                                color:
                                    Colors.white30)),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // GOOGLE BUTTON
                    Container(
                      height: 55,
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: signInWithGoogle,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color:
                                    Colors.white24),
                            borderRadius:
                                BorderRadius.circular(
                                    12),
                            color: isGoogleLoading
                                ? Colors.white10
                                : Colors.transparent,
                          ),
                          child: isGoogleLoading
                              ? const Center(
                                  child:
                                      CircularProgressIndicator(
                                          color: Colors
                                              .white),
                                )
                              : const Center(
                                  child: Text(
                                    "Sign in with Google",
                                    style: TextStyle(
                                        color: Colors
                                            .white,
                                        fontSize: 16),
                                  ),
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // PHONE BUTTON
                    Container(
                      height: 55,
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const PhoneScreen(),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color:
                                    Colors.white24),
                            borderRadius:
                                BorderRadius.circular(
                                    12),
                          ),
                          child: const Center(
                            child: Text(
                              "Continue with Phone Number",
                              style: TextStyle(
                                  color:
                                      Colors.white,
                                  fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account? ",
                          style: TextStyle(
                              fontSize: 14,
                              color:
                                  Colors.cyanAccent),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const SignupScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}