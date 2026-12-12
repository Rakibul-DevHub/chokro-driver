import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IncomeController extends GetxController {
  // ==========================================
  // REACTIVE STATE
  // ==========================================
  final currentBalance = 1850.00.obs;

  // Strictly typed as a List of Maps where keys and values are Strings
  final incomeHistory = <Map<String, String>>[
    {
      "name": "Tanvir Islam",
      "type": "Bike Pool",
      "time": "Today 8:30 AM",
      "amount": "86.00",
    },
    {
      "name": "Rafiqul Alam",
      "type": "Car Pool",
      "time": "Yesterday 6:00 PM",
      "amount": "170.00",
    },
  ].obs;

  /// Total sum of all ride values in [incomeHistory].
  double get totalRideValue => incomeHistory.fold<double>(
        0.0,
        (sum, item) => sum + (double.tryParse(item['amount'] ?? '') ?? 0.0),
      );

  // ==========================================
  // ACTIONS
  // ==========================================
  void withdrawMoney() {
    Get.snackbar(
      "Withdraw",
      "Opening bKash/Nagad withdraw options...",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  // Example method to add income dynamically
  void addIncome({
    required String name,
    required String type,
    required String time,
    required double amount,
  }) {
    // Add to top of the list
    incomeHistory.insert(0, {
      "name": name,
      "type": type,
      "time": time,
      "amount": amount.toStringAsFixed(2),
    });

    // Update the wallet balance
    currentBalance.value += amount;
  }
}