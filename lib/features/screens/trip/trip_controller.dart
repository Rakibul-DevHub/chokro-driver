import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TripController extends GetxController {
  // Stats Data
  final totalRides = 32.obs;
  final totalEarnings = "18,500".obs; // String to keep the comma
  final driverRating = 5.0.obs;

  // Running Ride Data
  final isActive = true.obs;
  final activePassengers = <String>[].obs; // Empty means no passengers

  // Scheduled Routes Data
  final scheduledRoutes = [
    {
      "route": "Mirpur 10 ➔ Gulshan 1",
      "type": "Full Month",
      "schedule": "Sun-Thu (22 days/mo) • 8:00 AM & 5:30 PM",
      "vehicle": "Bike",
    }
  ].obs;
}