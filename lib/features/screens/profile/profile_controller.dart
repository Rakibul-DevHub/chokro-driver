import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/auth_controller.dart';

class ProfileController extends GetxController {
  // ==========================================
  // DRIVER DATA
  // ==========================================
  final driverName = "Driver".obs;
  final driverPhone = "+880 1712-345678".obs;
  final driverRating = 4.8.obs;
  final totalTrips = 32.obs;

  // ==========================================
  // VEHICLE DATA
  // ==========================================
  final vehicleType = "Bike".obs; // Bike, CNG, Car
  final vehicleModel = "Bajaj Pulsar 150".obs;
  final vehiclePlate = "DHAKA METRO-HA-12-3456".obs;

  AuthController? get _auth =>
      Get.isRegistered<AuthController>() ? Get.find<AuthController>() : null;

  @override
  void onInit() {
    super.onInit();
    final auth = _auth;
    if (auth != null) {
      _syncFromUser(auth.cachedUser);
      ever<Map<String, dynamic>>(auth.cachedUser, _syncFromUser);
    }
  }

  void _syncFromUser(Map<String, dynamic> user) {
    final name = user['name']?.toString();
    final phone = user['phone']?.toString() ??
        Supabase.instance.client.auth.currentUser?.phone;

    if (name != null && name.isNotEmpty) {
      driverName.value = name;
    }
    if (phone != null && phone.isNotEmpty) {
      driverPhone.value = phone;
    }
  }

  // ==========================================
  // ACTIONS
  // ==========================================

  // Open dialog to update vehicle info
  void openUpdateVehicleDialog(BuildContext context) {
    final typeCtrl = TextEditingController(text: vehicleType.value);
    final modelCtrl = TextEditingController(text: vehicleModel.value);
    final plateCtrl = TextEditingController(text: vehiclePlate.value);

    Get.dialog(
      AlertDialog(
        title: const Text("Update Vehicle", style: TextStyle(fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(
                labelText: "Vehicle Type",
                hintText: "e.g., Bike, CNG, Car",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: modelCtrl,
              decoration: const InputDecoration(
                labelText: "Model",
                hintText: "e.g., Bajaj Pulsar",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: plateCtrl,
              decoration: const InputDecoration(
                labelText: "Registration Number",
                hintText: "e.g., DHAKA METRO-HA-12-3456",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              vehicleType.value = typeCtrl.text.trim();
              vehicleModel.value = modelCtrl.text.trim();
              vehiclePlate.value = plateCtrl.text.trim();

              Get.back();
              Get.snackbar(
                "Success",
                "Vehicle information updated successfully.",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            child: const Text("Save Changes"),
          ),
        ],
      ),
    );
  }

  // Settings actions
  Future<void> logout() async {
    final shouldLogout = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldLogout == true && _auth != null) {
      await _auth!.logout();
    }
  }
}
