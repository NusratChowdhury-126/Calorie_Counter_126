
import 'package:dart_project/pages/sign_in_page.dart';
import 'package:dart_project/pages/welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://thhxfwmsxkcpwttbrtyt.supabase.co',
    anonKey:'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRoaHhmd21zeGtjcHd0dGJydHl0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTczNTk4MjksImV4cCI6MjA3MjkzNTgyOX0.-_vG_9YR4RclFF25qwaJdmKlawSBGcR3DlhZb5660TI',
    debug: true,
  );

  runApp(const CalorieApp());
}

class CalorieApp extends StatelessWidget {
  const CalorieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calorie Counter',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const WelcomePage(),

    );
  }
}

class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  Session? _session;

  @override
  void initState() {
    super.initState();

    // Get current session
    _session = Supabase.instance.client.auth.currentSession;

    // Listen to auth state changes
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      setState(() {
        _session = data.session;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_session != null) {
      return const HomePage();
    } else {
      return const SignInPage();
    }
  }
}
