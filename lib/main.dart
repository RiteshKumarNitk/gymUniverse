import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_strategy/url_strategy.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Remove # from Flutter Web URLs
  setPathUrlStrategy();

  // ✅ Initialize Supabase
  try {
    await Supabase.initialize(
      url: 'https://cupmstjfvwljsakfbhva.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImN1cG1zdGpmdndsanNha2ZiaHZhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjExNDEwMjIsImV4cCI6MjA3NjcxNzAyMn0.yOkNCBnGAvL6ZaZEoiCyaCtDEH57BkC59LOg9Rk0NU8',
      debug: true, // Helpful during local dev
    );
    debugPrint('✅ Supabase initialized');
  } catch (e) {
    debugPrint('❌ Supabase init failed: $e');
  }

  runApp(const GymApp());
}

class GymApp extends StatelessWidget {
  const GymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Gym Management App',
      theme: AppTheme.light,
      routerConfig: router, // From routes/app_routes.dart
    );
  }
}