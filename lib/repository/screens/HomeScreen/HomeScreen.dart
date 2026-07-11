import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:blinkit_clone_app/repository/screens/CustomAvatar/CustomAvatar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String userName = "";
  String address = "";
  String userEmail = "";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        userName = "Guest User";
        address = "Sign in to view address";
        userEmail = "Not signed in";
        isLoading = false;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'name': user.displayName ?? "User",
          'email': user.email ?? "",
          'address': "Add your address",
          'createdAt': FieldValue.serverTimestamp(),
        });

        setState(() {
          userName = user.displayName ?? "User";
          address = "Add your address";
          userEmail = user.email ?? "";
          isLoading = false;
        });

        return;
      }

      final data = doc.data();
      
      setState(() {
        userName = data?['name'] ?? user.displayName ?? "User";
        address = data?['address'] ?? "Add your address";
        userEmail = data?['email'] ?? user.email ?? "";
        isLoading = false;
      });
      
    } catch (e) {
      print("Error fetching user data: $e");
      setState(() {
        userName = user.displayName ?? "User";
        address = "Address not available";
        userEmail = user.email ?? "";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive sizing
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return isLoading
        ? const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          )
        : Container(
            color: Colors.grey.shade100,
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [

                    /// HEADER - Responsive height based on screen
                    Container(
                      width: screenWidth,
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.04, // 4% of screen width
                        vertical: screenHeight * 0.02, // 2% of screen height
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF0F4C5C),
                            Color(0xFF1B6B7A)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(25),
                          bottomRight: Radius.circular(25),
                        ),
                      ),
                      child: Column(
                        children: [

                          /// Deliver + Avatar - Responsive row
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Deliver to section - takes remaining space
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Deliver to",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                     SizedBox(height: screenHeight * 0.01),
                                    Text(
                                      userEmail, // Show email instead of address
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),

                              /// Custom Avatar - fixed size
                              Container(
                                margin: EdgeInsets.only(left: screenWidth * 0.02),
                                child: CustomAvatar(name: userName),
                              ),
                            ],
                          ),

                          SizedBox(height: screenHeight * 0.02), // 2% of screen height

                          /// Search Bar - Full width with responsive padding
                          Material(
                            elevation: 2,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: screenWidth,
                              child: TextField(
                                decoration: InputDecoration(
                                  prefixIcon:
                                      const Icon(Icons.search, color: Colors.grey),
                                  hintText:
                                      "Search for Medicines/Lab Tests/...",
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: screenWidth * 0.035, // Responsive font
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: screenHeight * 0.015, // 1.5% of height
                                    horizontal: screenWidth * 0.03, // 3% of width
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: screenHeight * 0.01), // 2.5% of screen height

                          /// SAVE 25% - Responsive text
                          Text(
                            "SAVE 25%",
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: screenWidth * 0.07, // 7% of screen width
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          
                          SizedBox(height: screenHeight * 0.01), // 0.5% of screen height
                          
                          Text(
                            "On Medicine & Healthcare Orders",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: screenWidth * 0.035, // 3.5% of screen width
                            ),
                            textAlign: TextAlign.center,
                          ),
                          
                          SizedBox(height: screenHeight * 0.01), // 1% of screen height
                        ],
                      ),
                    ),

                    SizedBox(height: screenHeight * 0.025), // 2.5% of screen height

                    /// Cards Section - Responsive grid
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.04, // 4% of screen width
                      ),
                      child: Row(
                        children: [
                          /// Medicine Orders Card
                          Expanded(
                            child: _buildResponsiveCard(
                              title: "Medicine Orders",
                              icon: Icons.medication,
                              color: Colors.blue,
                              screenWidth: screenWidth,
                            ),
                          ),
                          
                          SizedBox(width: screenWidth * 0.04), // 4% gap between cards
                          
                          /// Online Physio Card
                          Expanded(
                            child: _buildResponsiveCard(
                              title: "Online Physio",
                              icon: Icons.fitness_center,
                              color: Colors.green,
                              screenWidth: screenWidth,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: screenHeight * 0.03), // 3% of screen height
                    
                    /// Additional responsive content can be added here
                    
                  ],
                ),
              ),
            ),
          );
  }

  /// Helper method to build responsive cards
  Widget _buildResponsiveCard({
    required String title,
    required IconData icon,
    required Color color,
    required double screenWidth,
  }) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04), // 4% of screen width
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: screenWidth * 0.08, // 8% of screen width (responsive icon)
            color: color,
          ),
          SizedBox(height: screenWidth * 0.02), // 2% of screen width
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: screenWidth * 0.035, // 3.5% of screen width
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}