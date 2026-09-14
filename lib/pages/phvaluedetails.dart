import 'package:flutter/material.dart';

class PhDetailsPage extends StatelessWidget {
  const PhDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("pH Details"),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          "pH Value Details",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}