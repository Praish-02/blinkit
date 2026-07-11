import 'package:blinkit_clone_app/repository/screens/OTP/OTPScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 🔹 TOP IMAGE SECTION
          Container(
            height: 300,
            width: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                    "assets/images/Gemini_Generated_Image_hnb7vjhnb7vjhnb7.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 🔹 LOGIN SECTION
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Login or Sign Up",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 📱 Phone TextField
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      decoration: InputDecoration(
                        hintText: "Enter 10 digit mobile number",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixText: "+91 ",
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter mobile number";
                        } else if (value.length != 10) {
                          return "Mobile number must be 10 digits";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // 🔘 Continue Button
                    // FIXED VERSION - Use Container with alignment instead of SizedBox with double.infinity
Container(
  width: double.infinity,
  height: 50,
  child: ElevatedButton(
    onPressed: () async {
      if (_formKey.currentState!.validate()) {
        await FirebaseAuth.instance.verifyPhoneNumber(
          phoneNumber: "+91${_phoneController.text}",
          verificationCompleted: (PhoneAuthCredential credential) async {
            await FirebaseAuth.instance.signInWithCredential(credential);
          },
          verificationFailed: (FirebaseAuthException e) {
            print("Verification Failed: ${e.message}");
          },
          codeSent: (String verificationId, int? resendToken) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OTPScreen(verificationid: verificationId),
              ),
            );
          },
          codeAutoRetrievalTimeout: (String verificationId) {},
        );
      }
    },
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.green, // Changed to simple green
      foregroundColor: Colors.white, // Optional: text color
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      elevation: 2, // Optional: adds slight shadow
    ),
    child: const Text(
      "Continue",
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    ),
  ),
)
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}