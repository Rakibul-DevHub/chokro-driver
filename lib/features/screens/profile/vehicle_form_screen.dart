import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme.dart';
import 'profile_controller.dart';

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  static const List<String> _vehicleTypes = ['Bike', 'CNG', 'Car'];

  final _formKey = GlobalKey<FormState>();
  late final ProfileController _profile = Get.find<ProfileController>();
  late String _selectedType;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _plateCtrl;

  @override
  void initState() {
    super.initState();
    _selectedType = _vehicleTypes.contains(_profile.vehicleType.value)
        ? _profile.vehicleType.value
        : 'Bike';
    _modelCtrl = TextEditingController(text: _profile.vehicleModel.value);
    _plateCtrl = TextEditingController(text: _profile.vehiclePlate.value);
  }

  @override
  void dispose() {
    _modelCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final saved = await _profile.saveVehicle(
      type: _selectedType,
      model: _modelCtrl.text.trim(),
      plate: _plateCtrl.text.trim().toUpperCase(),
    );
    if (saved && mounted) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _profile.hasVehicle;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: Text(
          isEditing ? "Edit Vehicle" : "Add Vehicle",
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Vehicle Type",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: _inputDecoration("Select vehicle type"),
                  items: _vehicleTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedType = val);
                  },
                ),
                const SizedBox(height: 18),

                const Text(
                  "Vehicle Model",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _modelCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration("e.g., Hornet 2.0 / Bajaj Pulsar"),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? "Model is required"
                      : null,
                ),
                const SizedBox(height: 18),

                const Text(
                  "Registration Number",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _plateCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: _inputDecoration("e.g., DHAKA METRO-HA-12-3456"),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? "Registration number is required"
                      : null,
                ),
                const SizedBox(height: 32),

                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed:
                          _profile.isSavingVehicle.value ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _profile.isSavingVehicle.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isEditing ? "Update Vehicle" : "Add Vehicle",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
      ),
    );
  }
}
