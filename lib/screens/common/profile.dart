import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
            SizedBox(height: 16),
            Text("Name: Farmer User", style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text("Email: farmer@example.com", style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text("Role: Seller/Buyer", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
