import 'package:flutter/material.dart';

class UserDetailsPage extends StatelessWidget {
  final Map<String, dynamic> userData;

  const UserDetailsPage({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Personal Information")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTile("Full Name", userData['name'] ?? "N/A"),
          _buildTile("Email", userData['email'] ?? "N/A"),
          _buildTile("Phone", userData['phone'] ?? "N/A"),
          _buildTile("Gender", userData['gender'] ?? "N/A"),
          _buildTile("Date of Birth", userData['dob'] ?? "N/A"),
          _buildTile("Role", userData['role'] ?? "N/A"),
        ],
      ),
    );
  }

  Widget _buildTile(String title, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }
}
