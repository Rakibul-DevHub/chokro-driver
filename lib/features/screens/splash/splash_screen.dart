import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme.dart';
import '../../navigation/bottom_nav.dart';
import '../auth/auth_controller.dart';
import '../auth/signup_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    // Animation controller runs for 1.2s
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Zoom-in: from 0.5 to 1.0 with a nice ease-out curve
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    // Fade-in: from 0 to 1
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    // Start the animation
    _controller.forward();

    // Check session after 2 seconds
    _navigationTimer?.cancel();
    _navigationTimer = Timer(const Duration(seconds: 2), _decideRoute);
  }

  /// Routes to [BottomNav] if a saved session restores, otherwise [SignupScreen].
  Future<void> _decideRoute() async {
    if (!mounted) return;

    final AuthController authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController(), permanent: true);

    bool isLoggedIn = false;
    try {
      isLoggedIn = await authController.tryRestoreSession();
    } catch (e) {
      debugPrint('[SPLASH] restore error: $e');
      isLoggedIn = false;
    }

    if (!mounted) return;

    if (isLoggedIn) {
      Get.offAll(
        () => const BottomNav(),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 400),
      );
    } else {
      Get.offAll(
        () => const SignupScreen(),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 400),
      );
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.directions_car, size: 80, color: Colors.white),
                const SizedBox(height: 16),
                const Text(
                  'Chokro',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'DRIVER',
                  style: TextStyle(
                    fontSize: 14,
                    letterSpacing: 4,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
