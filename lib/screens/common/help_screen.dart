import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Help & About App")),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          "This app helps farmers sell their agricultural waste and buyers purchase it for various uses.\n\n"
          "👉 Sellers can list waste items, set prices, and accept orders.\n"
          "👉 Buyers can browse categories, view items, and place orders.\n\n"
          "For support, contact: support@kisansetu.com",
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
