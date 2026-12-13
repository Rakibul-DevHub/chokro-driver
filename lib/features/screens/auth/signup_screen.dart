import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../theme.dart';
import '../../../widget/custom_button.dart';
import 'auth_controller.dart';
import 'otp_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController(/*text: "Rakibul"*/);
  final _mobileController = TextEditingController(/*text: "01766035958"*/);

  late final AuthController _authController = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController(), permanent: true);

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus(); // hide keyboard

    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final mobile = _mobileController.text.trim();

      final sent = await _authController.sendOtp(mobile, name);
      if (sent) {
        Get.to(() => OtpScreen(mobileNumber: mobile, name: name));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    kToolbarHeight -
                    48,
              ),
              child: IntrinsicHeight(
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Let's get started!",
                        style: TextStyle(fontSize: 24),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Enter your details to continue as a driver.",
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 40),

                      // ================= Name Field =================
                      const Text("Full Name",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration("Enter your name"),
                        validator: _validateName,
                      ),
                      const SizedBox(height: 20),

                      // ================= Mobile Field =================
                      const Text("Mobile Number",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        decoration: _inputDecoration("01XXXXXXXXX"),
                        validator: _validateMobile,
                        onFieldSubmitted: (_) => _onContinue(),
                      ),

                      const Spacer(),

                      // ================= Continue Button =================
                      Obx(
                        () => CustomButton(
                          text: _authController.isLoading.value
                              ? "Please wait..."
                              : "Continue",
                          onTap: () {
                            if (!_authController.isLoading.value) {
                              _onContinue();
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= VALIDATORS =================

  String? _validateName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return "Name is required";
    if (v.length < 3) return "Name must be at least 3 characters";
    if (v.length > 50) return "Name is too long";
    if (!RegExp(r"^[a-zA-Z\u0980-\u09FF\s'.-]+$").hasMatch(v)) {
      return "Name contains invalid characters";
    }
    return null;
  }

  String? _validateMobile(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return "Mobile number is required";
    // Bangladeshi mobile: 11 digits starting with 01
    if (!RegExp(r'^01[3-9]\d{8}$').hasMatch(v)) {
      return "Enter a valid BD number (e.g. 017XXXXXXXX)";
    }
    return null;
  }

  // ================= SHARED DECORATION =================

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}
