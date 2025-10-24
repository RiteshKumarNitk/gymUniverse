import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _loading = false;
  String _email = '';
  String _password = '';
  String _error = '';

  final List<String> _carouselTexts = [
    'Welcome to FitLife!',
    'Track your progress easily.',
    'Join the fitness revolution.',
  ];

  Future<void> _loginWithEmail() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final res = await http.post(
        Uri.parse("http://localhost:5000/api/auth/login"),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': _email, 'password': _password}),
      );

      final data = json.decode(res.body);

      if (res.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        await prefs.setString('role', data['user']['role']);
        await prefs.setBool('seen_intro', true);

        context.go('/dashboard', extra: {
          'name': data['user']['email'],
          'email': data['user']['email'],
          'photoUrl': '',
          'role': data['user']['role'],
        });
      } else {
        setState(() {
          _error = data['message'] ?? 'Login failed';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  void _skipLogin() {
    context.go(
      '/dashboard',
      extra: {'name': 'Guest User', 'email': '', 'photoUrl': '', 'role': 'guest'},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Image.network(
                'https://cdn.dribbble.com/userupload/42892161/file/original-8af6a870ca94d4f00bb67d16562c7ee1.jpg?resize=1024x768&vertical=center',
                height: 80,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 20),

              FlutterCarousel(
                options: FlutterCarouselOptions(
                  height: 300,
                  autoPlay: true,
                  enableInfiniteScroll: true,
                slideIndicator: CircularSlideIndicator(),
                  enlargeCenterPage: true,
                  viewportFraction: 0.7,
                ),
                items: [
                  'https://images.pexels.com/photos/791763/pexels-photo-791763.jpeg',
                  'https://images.pexels.com/photos/7673595/pexels-photo-7673595.jpeg',
                  'https://images.pexels.com/photos/3757954/pexels-photo-3757954.jpeg',
                ].map((imageUrl) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  );
                }).toList(),
              ),


             const Spacer(),

              if (_error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),

              TextField(
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) => _email = val,
              ),
              const SizedBox(height: 12),

              TextField(
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) => _password = val,
              ),
              const SizedBox(height: 20),

              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _loginWithEmail,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: Colors.blue[600],
                      ),
                      child: const Text("Login"),
                    ),

              TextButton(
                onPressed: _skipLogin,
                child: const Text(
                  'Skip for now',
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
