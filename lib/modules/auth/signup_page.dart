import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  String _fullName = '';
  String _email = '';
  String _password = '';
  String _phone = '';
  bool _loading = false;
  String _error = '';

  Future<void> _signUp() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final res = await authService.signUp(_email, _password, _fullName, _phone);
      if (res.user != null) {
        // ✅ Redirect to login after successful signup
        if (!mounted) return;
        context.go('/login');
      } else {
        setState(() => _error = 'Sign up failed');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Text('Sign Up', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 20),

              if (_error.isNotEmpty)
                Text(_error, style: const TextStyle(color: Colors.red)),

              TextField(
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                onChanged: (v) => _fullName = v,
              ),
              const SizedBox(height: 12),

              TextField(
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
                onChanged: (v) => _email = v,
              ),
              const SizedBox(height: 12),

              TextField(
                decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                obscureText: true,
                onChanged: (v) => _password = v,
              ),
              const SizedBox(height: 12),

              TextField(
                decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
                keyboardType: TextInputType.phone,
                onChanged: (v) => _phone = v,
              ),
              const SizedBox(height: 20),

              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _signUp,
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                      child: const Text('Sign Up'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
