import 'package:flutter/material.dart';
import 'user_details_page.dart'; 
class ProfilePage extends StatelessWidget {
  final Map<String, dynamic> userData;

  const ProfilePage({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔹 USER CARD
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundImage: (userData['photoUrl'] ?? '').isNotEmpty
                          ? NetworkImage(userData['photoUrl'])
                          : null,
                      child: (userData['photoUrl'] ?? '').isEmpty
                          ? const Icon(Icons.person, size: 32)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userData['name'] ?? 'Guest User',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            userData['email'] ?? 'Email not available',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 MEMBERSHIP CARD
           _buildSectionCard(
                title: 'Membership Info',
                items: [
                  _buildItem(context, Icons.card_membership, 'Personal Information'),
                  _buildItem(context, Icons.payment, 'Payment Report'),
                  _buildItem(context, Icons.favorite, 'Health Assessment'),
                ],
              ),

            const SizedBox(height: 20),

            // 🔹 SUPPORT & SETTINGS CARD
            _buildSectionCard(
                title: 'Support & Settings',
                items: [
                  _buildItem(context, Icons.help_outline, 'Help & Support'),
                  _buildItem(context, Icons.business, 'Business Request'),
                  _buildItem(context, Icons.settings, 'Settings'),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> items}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, IconData icon, String label) {
  return ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: Colors.blue),
    title: Text(label),
    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    onTap: () {
      if (label == 'Personal Information') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserDetailsPage(userData: userData),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tapped: $label')),
        );
      }
    },
  );
}
}
