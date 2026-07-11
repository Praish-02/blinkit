import 'package:blinkit_clone_app/repository/screens/EmailVerificationScreen/EmailVerificationScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String selectedGender = "Male";
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  String getInitials(String name) {
    List<String> parts = name.trim().split(" ");
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> signUpUser() async {
  if (!_formKey.currentState!.validate()) return;

  if (mounted) setState(() => isLoading = true);

  try {
    UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    User user = userCredential.user!;

    // Update display name
    await user.updateDisplayName(nameController.text.trim());

    // Save user data to Firestore
    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .set({
      "name": nameController.text.trim(),
      "email": emailController.text.trim(),
      "gender": selectedGender,
    });

    // Send verification email
    await user.sendEmailVerification();

    if (!mounted) return;

    // Navigate to verification screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const EmailVerificationScreen(),
      ),
    );

  } on FirebaseAuthException catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message ?? "Signup Error")),
    );
  } finally {
    if (mounted) setState(() => isLoading = false);
  }
}
  InputDecoration customDecoration(String hint, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white70),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white60),
      filled: true,
      fillColor: Colors.black26,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
        
                  const SizedBox(height: 20),
        
                  const Text(
                    "Create Account",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                  ),
        
                  const SizedBox(height: 10),
        
                  const Text(
                    "For Medicines",
                    style: TextStyle(color: Colors.white70),
                  ),
        
                  const SizedBox(height: 30),
        
                  /// Avatar Preview
                  Center(
                    child: CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.grey[800],
                      child: Text(
                        nameController.text.isEmpty
                            ? "?"
                            : getInitials(nameController.text),
                        style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
        
                  const SizedBox(height: 30),
        
                  /// Full Name
                  TextFormField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: customDecoration("Full Name", Icons.person),
                    onChanged: (_) => setState(() {}),
                    validator: (value) =>
                        value!.isEmpty ? "Name required" : null,
                  ),
        
                  const SizedBox(height: 20),
        
                  /// Email
                  TextFormField(
                    controller: emailController,
                    style: const TextStyle(color: Colors.white),
                    decoration: customDecoration("Email Address", Icons.email),
                    validator: (value) {
                      if (value!.isEmpty) return "Email required";
                      if (!value.contains("@")) return "Enter valid email";
                      return null;
                    },
                  ),
        
                  const SizedBox(height: 20),
        
                  /// Gender Dropdown
                  DropdownButtonFormField(
                    dropdownColor: const Color(0xFF1B263B),
                    value: selectedGender,
                    style: const TextStyle(color: Colors.white),
                    decoration:
                        customDecoration("Gender", Icons.person_outline),
                    items: ["Male", "Female", "Other"]
                        .map((gender) => DropdownMenuItem(
                              value: gender,
                              child: Text(gender,
                                  style: const TextStyle(color: Colors.white)),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedGender = value!;
                      });
                    },
                  ),
        
                  const SizedBox(height: 20),
        
                  /// Password
                  TextFormField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    style: const TextStyle(color: Colors.white),
                    decoration: customDecoration("Password", Icons.lock)
                        .copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.white70,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value!.length < 6) {
                        return "Minimum 6 characters required";
                      }
                      return null;
                    },
                  ),
        
                  const SizedBox(height: 20),
        
                  /// Confirm Password
                  TextFormField(
                    controller: confirmPasswordController,
                    obscureText: obscureConfirmPassword,
                    style: const TextStyle(color: Colors.white),
                    decoration:
                        customDecoration("Confirm Password", Icons.lock_outline)
                            .copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.white70,
                        ),
                        onPressed: () {
                          setState(() {
                            obscureConfirmPassword =
                                !obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value != passwordController.text) {
                        return "Passwords do not match";
                      }
                      return null;
                    },
                  ),
        
                  const SizedBox(height: 30),
        
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : signUpUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white)
                          : const Text("Create Account",
                              style: TextStyle(fontSize: 16,color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 30),

                  Container(
  width: double.infinity,
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.grey.shade900,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
      color: Colors.grey.shade700,
    ),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: const [

      /// Row with icon + title
      Row(
        children: [
          Icon(Icons.mark_email_read_outlined,
              color: Colors.white70),
          SizedBox(width: 10),
          Text(
            "Email verification required",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),

      SizedBox(height: 8),

      Text(
        "You'll need to verify your email before logging in",
        style: TextStyle(
          color: Colors.white60,
          fontSize: 14,
        ),
      ),

      Divider(height: 20, color: Colors.white24),

      Row(
        children: [
          Icon(Icons.info_outline,
              size: 18, color: Colors.blue),
          SizedBox(width: 8),
          SingleChildScrollView(
            child: Text(
              " After One Click PLease bac On Create Account go to the Login paze try to signin and Check your Inbox or Spam",
              style: TextStyle(
                color: Colors.blue,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    ],
  ),
)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}