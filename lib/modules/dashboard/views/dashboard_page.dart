import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart'; // ❌ Not needed
import 'package:supabase_flutter/supabase_flutter.dart'; // ✅ Import Supabase
import 'package:go_router/go_router.dart';
import 'home_page.dart';
import 'exercise_page.dart';
import 'profile_page.dart';
import '../../models/games/views/choose_game_page.dart';

class DashboardPage extends StatefulWidget {
  // ✅ 1. Remove the userData parameter
  // final Map<String, dynamic> userData;
  // const DashboardPage({super.key, required this.userData});

  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const HomePage(),
      const ExercisePage(),
      const ChooseGamePage(),
      // ✅ 2. Call ProfilePage without userData
      const ProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _logout() async {
    // ✅ 3. Fix logout to use Supabase
    try {
      await Supabase.instance.client.auth.signOut();
      if (context.mounted) {
        context.go('/login');
      }
    } catch (e) {
      // Handle potential errors, e.g., show a snackbar
      debugPrint("Error during logout: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Hub'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        // ✅ Pro Tip: Set 'type' to fixed to ensure background color is applied
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue, // Changed for better visibility
        unselectedItemColor: Colors.grey, // Changed for better visibility
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Exercise',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.videogame_asset),
            label: 'Games',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
