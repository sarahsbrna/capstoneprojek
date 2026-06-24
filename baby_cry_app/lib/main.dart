import 'package:baby_cry_app/providers/home_provider.dart';
import 'package:flutter/material.dart';
import 'screens/role_selection_screen.dart'; 
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()), 
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Baby Cry App',
      theme: ThemeData(
        fontFamily: 'Poppins', // Jika Anda sudah install font
      ),
      home: const RoleSelectionScreen(),
    );
  }
}