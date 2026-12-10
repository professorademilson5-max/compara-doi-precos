import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'providers/app_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAUeqEMkhHUh2r5K-y8z1UWAJxn93NUO6Y",
        appId: "1:857825674780:web:ce9cbcd7441e0d385741d9",
        messagingSenderId: "857825674780",
        projectId: "comparadoisprecos",
        authDomain: "comparadoisprecos.firebaseapp.com",
        databaseURL: "https://comparadoisprecos-default-rtdb.firebaseio.com",
        storageBucket: "comparadoisprecos.firebasestorage.app",
      ),
    );
  } catch (e) {
    debugPrint('Erro ao inicializar Firebase: $e');
  }
  runApp(const ComparaAdminApp());
}

class ComparaAdminApp extends StatelessWidget {
  const ComparaAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: MaterialApp(
        title: 'Compara Dois Preços - Admin',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: StreamBuilder(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasData) {
              return MainLayout(authService: authService);
            }
            return LoginScreen(authService: authService);
          },
        ),
      ),
    );
  }
}
