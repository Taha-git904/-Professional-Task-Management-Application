import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/firebase_task_service.dart';
import 'services/task_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseAvailable = false;

  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      firebaseAvailable = true;
    } catch (_) {
      // Fallback to local demo mode when Firebase initialization fails.
      firebaseAvailable = false;
    }
  }

  runApp(ProfessionalTaskApp(firebaseAvailable: firebaseAvailable));
}

class ProfessionalTaskApp extends StatefulWidget {
  const ProfessionalTaskApp({
    super.key,
    this.authService,
    this.taskService,
    this.firebaseAvailable = false,
  });

  final AuthService? authService;
  final TaskService? taskService;
  final bool firebaseAvailable;

  @override
  State<ProfessionalTaskApp> createState() => _ProfessionalTaskAppState();
}

class _ProfessionalTaskAppState extends State<ProfessionalTaskApp> {
  late final AuthService _authService;
  late TaskService _taskService;
  AppUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ??
        (widget.firebaseAvailable ? FirebaseAuthService() : DemoAuthService());
    _taskService = widget.taskService ?? DemoTaskService();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Professional Task Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      home: _currentUser == null
          ? AuthScreen(
              authService: _authService,
              onAuthenticated: (user) {
                if (widget.firebaseAvailable) {
                  _taskService = FirebaseTaskService(userId: user.id);
                }
                setState(() {
                  _currentUser = user;
                });
              },
            )
          : HomeScreen(
              user: _currentUser!,
              authService: _authService,
              taskService: _taskService,
              onSignOut: () async {
                await _authService.signOut();
                if (widget.firebaseAvailable) {
                  _taskService = DemoTaskService();
                }
                setState(() {
                  _currentUser = null;
                });
              },
            ),
    );
  }
}
