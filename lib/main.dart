import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'features/screens/splash/splash_screen.dart';
import 'theme.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(const ChokroDriverApp());
}

class ChokroDriverApp extends StatelessWidget {
  const ChokroDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chokro Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryBlue,
        scaffoldBackgroundColor: AppColors.backgroundGrey,
      ),
      home: const SplashScreen(),
    );
  }
}