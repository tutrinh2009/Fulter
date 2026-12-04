import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_notifier.dart';
import 'providers/product_notifier.dart';
import 'screens/login.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductNotifier()..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(),
        ),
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
      title: 'ShopEasy',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF8B1E41),
      ),
      home: const LoginScreen(),
    );
  }
}