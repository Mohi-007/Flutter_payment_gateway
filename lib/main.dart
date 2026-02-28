import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const UpiApp());
}

class UpiApp extends StatelessWidget {
  const UpiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tidy Life Corp',
      theme: ThemeData(
        primarySwatch: Colors.red, // red theme
      ),
      home: const AppSplash(),
    );
  }
}

class AppSplash extends StatelessWidget {
  const AppSplash({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    });

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // SPLASH IMAGE (CENTER)
            Image.asset(
              'assets/splash.png',
              height: 120,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 25),

            // APP NAME
            const Text(
              "Tidy Life Corp",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // TAGLINE
            const Text(
              "Invest in Yourself.",
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
