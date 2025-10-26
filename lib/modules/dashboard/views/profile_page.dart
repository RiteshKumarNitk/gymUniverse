import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ✅ Import Supabase
import 'user_details_page.dart';

// ✅ 1. Convert to a StatefulWidget
class ProfilePage extends StatefulWidget {
  // ✅ 2. Remove the userData parameter
  // const ProfilePage({super.key, required this.userData});
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // ✅ 3. Create state variables to hold the data
  String _name = 'Guest User';
  String _email = 'Email not available';
  String _phone = 'Phone not available';
  String _photoUrl = '';
  Map<String, dynamic> _fullUserData = {}; // For passing to UserDetailsPage

  @override
  void initState() {
    super.initState();
    // ✅ 4. Load the user data when the widget is built
    _loadUserData();
  }

  void _loadUserData() {
    // Get the current user directly from Supabase
    final currentUser = Supabase.instance.client.auth.currentUser;

    if (currentUser != null) {
      // Get the metadata (where 'full_name' and 'phone' are stored)
      final userMetadata = currentUser.userMetadata;

      setState(() {
        // Email is on the main user object
        _email = currentUser.email ?? 'Email not available';

        // ✅ IMPORTANT: Your auth service saves 'full_name',
        // but your old code looked for 'name'. We fix that here.
        _name = userMetadata?['full_name'] ?? 'Guest User';
        _phone = userMetadata?['phone'] ?? 'Phone not available';
        _photoUrl = userMetadata?['photoUrl'] ?? '';

        // Build the map to pass to the UserDetailsPage
        _fullUserData = {
          'name': _name,
          'email': _email,
          'phone': _phone,
          'photoUrl': _photoUrl,
          // Add any other data from metadata if needed
          ...(userMetadata ?? {}),
        };
      });
    }
  }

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
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      // ✅ 5. Use state variables
                      backgroundImage:
                          _photoUrl.isNotEmpty ? NetworkImage(_photoUrl) : null,
                      child: _photoUrl.isEmpty
                          ? const Icon(Icons.person, size: 32)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _name, // ✅ Use state variable
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _email, // ✅ Use state variable
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _phone, // ✅ Use state variable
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

  Widget _buildSectionCard(
      {required String title, required List<Widget> items}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
              // ✅ 6. Pass the loaded user data map
              builder: (_) => UserDetailsPage(userData: _fullUserData),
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
