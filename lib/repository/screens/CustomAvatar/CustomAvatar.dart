import 'package:flutter/material.dart';

class CustomAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;

  const CustomAvatar({
    super.key,
    required this.name,
    this.imageUrl,
  });

  String getInitials(String name) {
    List<String> parts = name.trim().split(" ");
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: Colors.green,
      backgroundImage:
          imageUrl != null ? NetworkImage(imageUrl!) : null,
      child: imageUrl == null
          ? Text(
              getInitials(name),
              style: const TextStyle(color: Colors.white),
            )
          : null,
    );
  }
}