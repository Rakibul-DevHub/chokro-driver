import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/screens/splash/splash_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Ignore missing .env file
  }

  await Supabase.initialize(
    url: 'https://bforjrsbilzccgcfspjv.supabase.co',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  runApp(const ChokroDriverApp());
}

class ChokroDriverApp extends StatelessWidget {
  const ChokroDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Chokro Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryBlue,
        scaffoldBackgroundColor: AppColors.backgroundGrey,
      ),
      builder: (context, child) {
        ErrorWidget.builder = (details) {
          if (kReleaseMode) return const SizedBox.shrink();
          return ErrorWidget(details.exception);
        };
        return child ?? const SizedBox.shrink();
      },
      home: const SplashScreen(),
    );
  }
}
