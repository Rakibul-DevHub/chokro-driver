import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme.dart';

class HomeController extends GetxController {
  // ==========================================
  // REACTIVE STATE
  // ==========================================
  final selectedService = 0.obs;
  final selectedVehicle = 0.obs;
  final onlyFemale = false.obs;
  final availableSeats = 1.obs;
  final farePerSeat = 45.obs;
  final poolType = 0.obs; // 0 = Single Day, 1 = Full Month
  final isOnline = false.obs;
  final selectedTimePill = 0.obs;

  // Location
  final startLocation = "Mirpur 10 Circle, Dhaka".obs;
  final destination = "Gulshan 1 DCC Market".obs;

  // Date/Time
  final selectedDate = "01-Dec-2026".obs;
  final selectedTime = "08:15 AM".obs;

  // Sample vehicle labels (Bangla)
  final vehicleLabels = ["বাইক", "সিএনজি", "কার"];

  // ==========================================
  // DERIVED COLORS
  // ==========================================
  Color get headerColor =>
      isOnline.value ? AppColors.greenBorder : AppColors.primaryBlue;

  // ==========================================
  // ACTIONS
  // ==========================================
  void selectService(int index) => selectedService.value = index;
  void selectVehicle(int index) => selectedVehicle.value = index;
  void selectPoolType(int index) => poolType.value = index;
  void toggleOnlyFemale(bool value) => onlyFemale.value = value;
  void incrementSeats() => availableSeats.value++;
  void decrementSeats() {
    if (availableSeats.value > 1) availableSeats.value--;
  }

  void selectTimePill(int index) => selectedTimePill.value = index;

  void toggleOnline() {
    isOnline.value = !isOnline.value;
    Get.snackbar(
      isOnline.value ? "Online" : "Offline",
      isOnline.value
          ? "You are now visible to riders."
          : "You are offline.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isOnline.value ? Colors.green : Colors.grey,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void updateStartLocation(String value) => startLocation.value = value;
  void updateDestination(String value) => destination.value = value;
  void updateDate(String value) => selectedDate.value = value;
  void updateTime(String value) => selectedTime.value = value;

  // ==========================================
  // SUBMIT
  // ==========================================
  void postRoute() {
    if (startLocation.value.isEmpty || destination.value.isEmpty) {
      Get.snackbar(
        "Missing Info",
        "Please enter start location and destination.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final payload = {
      "service":
      ["Carpooling", "Ride Share", "Intercity"][selectedService.value],
      "vehicle": vehicleLabels[selectedVehicle.value],
      "poolType": poolType.value == 0 ? "Single Day" : "Full Month",
      "start": startLocation.value,
      "destination": destination.value,
      "date": selectedDate.value,
      "time": selectedTime.value,
      "seats": availableSeats.value,
      "fare": farePerSeat.value,
      "onlyFemale": onlyFemale.value,
    };

    debugPrint("POST ROUTE => $payload");

    Get.snackbar(
      "Route Posted ✅",
      "Your route has been published successfully.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}