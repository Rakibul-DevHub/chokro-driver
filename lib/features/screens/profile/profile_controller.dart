import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  // ==========================================
  // DRIVER DATA
  // ==========================================
  final driverName = "sda".obs;
  final driverPhone = "+880 1712-345678".obs;
  final driverRating = 4.8.obs;
  final totalTrips = 32.obs;

  // ==========================================
  // VEHICLE DATA
  // ==========================================
  final vehicleType = "Bike".obs; // Bike, CNG, Car
  final vehicleModel = "Bajaj Pulsar 150".obs;
  final vehiclePlate = "DHAKA METRO-HA-12-3456".obs;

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
            // Vehicle Type (Dropdown simulation via text for simplicity, or use DropdownButton)
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(
                labelText: "Vehicle Type",
                hintText: "e.g., Bike, CNG, Car",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            // Model
            TextField(
              controller: modelCtrl,
              decoration: const InputDecoration(
                labelText: "Model",
                hintText: "e.g., Bajaj Pulsar",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            // Plate Number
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
              // Save logic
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
  void logout() {
    Get.snackbar(
      "Logged Out",
      "You have been logged out safely.",
      snackPosition: SnackPosition.BOTTOM,
    );
    // Get.offAll(() => const LoginScreen());
  }
}