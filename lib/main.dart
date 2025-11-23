import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'registration_screen.dart';
import 'forgot_password_screen.dart';
import 'home.dart';
import 'calendar.dart';
import 'category.dart';
import 'settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zxwnnfyfunlofjlslabs.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp4d25uZnlmdW5sb2ZqbHNsYWJzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM3MTYxNDIsImV4cCI6MjA3OTI5MjE0Mn0.i2jc9jQi-hisyP5vemb20ebOsfseqKHRFCUlC9R1cBE',
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final Map<String, List<Map<String, dynamic>>> _sharedTasks = {};

  void _updateTasks(Map<String, List<Map<String, dynamic>>> newTasks) {
    setState(() {
      _sharedTasks.clear();
      _sharedTasks.addAll(newTasks);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        useMaterial3: true,
      ),
      // ВСЕГДА запускаем с AuthScreen
      home: const AuthScreen(),
      routes: {
        '/auth': (context) => const AuthScreen(),
        '/registration': (context) => const RegistrationScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/home': (context) => HomeScreen(
          tasksByDate: _sharedTasks,
          onTasksUpdated: _updateTasks,
        ),
        '/calendar': (context) => CalendarScreen(
          tasksByDate: _sharedTasks,
          onTasksUpdated: _updateTasks,
        ),
        '/category': (context) => CategoryScreen(
          tasksByDate: _sharedTasks,
          onTasksUpdated: _updateTasks,
        ),
        '/settings': (context) => SettingsScreen(
          tasksByDate: _sharedTasks,
          onTasksUpdated: _updateTasks,
        ),
      },
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaleFactor: 1.0,
          ),
          child: child!,
        );
      },
    );
  }
}