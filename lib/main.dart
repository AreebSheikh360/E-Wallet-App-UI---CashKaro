import 'package:mydemo/screens/services_page.dart';
import 'package:mydemo/screens/splash_screen.dart';
import 'package:mydemo/screens/transfer_screen.dart';
import 'package:mydemo/screens/transfer_to_bank.dart';
import 'package:mydemo/screens/transfer_to_friend.dart';
import 'package:flutter/material.dart';
import 'package:mydemo/screens/login_screen.dart';
import 'package:mydemo/screens/home_screen.dart';
import 'package:mydemo/screens/signup_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  static const Color primary = Color(0xFF6C3BFF);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sab_CashKaro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: primary,
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        useMaterial3: true,
      ),
      home: const SplashScreen(),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/service': (context) => const ServicesPage(),
        '/home': (context) => const HomeScreen(),
        '/transfer': (context) => const TransferScreen(),
        '/transfer_to_bank': (context) => const TransferToBankScreen(),
        '/transfer_to_friend': (context) => const TransferToFriendScreen(),
      },
    );
  }
}