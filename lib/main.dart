import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'firebase_options.dart';
import 'screens/home/home_dashboard_screen.dart';
import 'screens/placeholders/placeholder_screens.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const NextReadsApp());
}

class NextReadsApp extends StatelessWidget {
  const NextReadsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NextReads',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}

// Shows the login flow when signed out and the home dashboard when signed in.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data == null) {
          // If sign-out happened on a pushed screen (e.g. Profile), drop back
          // to the root so no screen keeps reading a signed out library.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          });
          // TODO: replace with real login screen.
          return const LoginPlaceholder();
        }
        // Key on uid so the dashboard rebuilds its streams for a new user.
        return HomeDashboardScreen(key: ValueKey(snapshot.data!.uid));
      },
    );
  }
}
