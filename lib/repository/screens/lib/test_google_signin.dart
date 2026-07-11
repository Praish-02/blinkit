import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class TestGoogleSignIn extends StatefulWidget {
  const TestGoogleSignIn({super.key});

  @override
  State<TestGoogleSignIn> createState() => _TestGoogleSignInState();
}

class _TestGoogleSignInState extends State<TestGoogleSignIn> {
  bool isLoading = false;
  String debugMessage = "Ready to test...";
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> testGoogleSignIn() async {
    setState(() {
      isLoading = true;
      debugMessage = "Starting Google Sign-In...";
    });

    try {
      print("🔵 STEP 1: Initializing GoogleSignIn");
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );

      print("🔵 STEP 2: Attempting to sign in");
      setState(() => debugMessage = "Opening Google sign-in dialog...");
      
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        print("🟠 STEP 3: User cancelled");
        setState(() {
          debugMessage = "Sign in cancelled by user";
          isLoading = false;
        });
        return;
      }

      print("🟢 STEP 3: User selected - ${googleUser.email}");
      setState(() => debugMessage = "User selected: ${googleUser.email}");

      print("🔵 STEP 4: Getting authentication details");
      final GoogleSignInAuthentication googleAuth = 
          await googleUser.authentication;
      
      print("🟢 STEP 4: Auth received - Token exists: ${googleAuth.idToken != null}");
      setState(() => debugMessage = "Authentication received");

      print("🔵 STEP 5: Creating Firebase credential");
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print("🔵 STEP 6: Signing in to Firebase");
      setState(() => debugMessage = "Signing in to Firebase...");
      
      final userCredential = await _auth.signInWithCredential(credential);
      
      print("✅ STEP 7: Success! User: ${userCredential.user?.displayName}");
      setState(() {
        debugMessage = "SUCCESS! Logged in as: ${userCredential.user?.displayName}";
        isLoading = false;
      });

    } catch (e, stackTrace) {
      print("❌ ERROR: $e");
      print("❌ Stack trace: $stackTrace");
      
      String errorMessage = "Error: ${e.toString()}";
      
      // Handle specific errors
      if (e.toString().contains('network_error')) {
        errorMessage = "Network error - Check internet connection";
      } else if (e.toString().contains('sign_in_canceled')) {
        errorMessage = "Sign in cancelled";
      } else if (e.toString().contains('sign_in_failed')) {
        errorMessage = "Sign in failed - Check Firebase configuration";
      } else if (e.toString().contains('PlatformException')) {
        errorMessage = "Platform error - Check SHA-1 key and Firebase setup";
      }
      
      setState(() {
        debugMessage = errorMessage;
        isLoading = false;
      });
    }
  }

  Future<void> checkFirebaseConfig() async {
    setState(() => debugMessage = "Checking Firebase config...");
    
    try {
      // Try to get current user (doesn't require internet)
      final currentUser = _auth.currentUser;
      print("Current user: $currentUser");
      
      setState(() => debugMessage = "Firebase initialized. Current user: ${currentUser?.email ?? 'None'}");
    } catch (e) {
      setState(() => debugMessage = "Firebase error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Sign-In Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Debug message container
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey),
              ),
              child: Column(
                children: [
                  const Text(
                    'Debug Status:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    debugMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Test Google Sign-In button
            ElevatedButton.icon(
              onPressed: isLoading ? null : testGoogleSignIn,
              icon: const Icon(Icons.login),
              label: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Test Google Sign-In'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            
            const SizedBox(height: 15),
            
            // Check Firebase button
            ElevatedButton.icon(
              onPressed: checkFirebaseConfig,
              icon: const Icon(Icons.check_circle),
              label: const Text('Check Firebase Config'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Go back to login screen
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Back to Login'),
            ),
          ],
        ),
      ),
    );
  }
}
