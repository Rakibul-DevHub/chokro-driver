import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme.dart';

class RideRequest {
  final String id;
  final String riderName;
  final double rating;
  final String type;
  final String pickup;
  final String dropoff;
  final int fare;
  final String distance;
  final int seats;

  RideRequest({
    required this.id,
    required this.riderName,
    required this.rating,
    required this.type,
    required this.pickup,
    required this.dropoff,
    required this.fare,
    required this.distance,
    this.seats = 1,
  });
}

class HomeController extends GetxController {
  final isOnline = false.obs;
  final selectedVehicle = 0.obs;
  final selectedTimePill = 0.obs;
  final farePerSeat = 150.obs;
  final activeRide = Rxn<RideRequest>();

  final incomingRequests = <RideRequest>[
    RideRequest(
      id: 'REQ-101',
      riderName: 'Tanvir Ahmed',
      rating: 4.8,
      type: 'Carpooling',
      pickup: 'Mirpur 10 Roundabout',
      dropoff: 'Gulshan 1 Circle',
      fare: 150,
      distance: '8.2 km',
      seats: 2,
    ),
    RideRequest(
      id: 'REQ-102',
      riderName: 'Sadia Islam',
      rating: 4.9,
      type: 'Ride-Share',
      pickup: 'Uttara Sector 7',
      dropoff: 'Banani 11',
      fare: 320,
      distance: '11.5 km',
      seats: 1,
    ),
    RideRequest(
      id: 'REQ-103',
      riderName: 'Rafiqul Hasan',
      rating: 4.7,
      type: 'Intercity',
      pickup: 'Gabtoli Bus Terminal, Dhaka',
      dropoff: 'Zindabazar, Sylhet',
      fare: 2800,
      distance: '240 km',
      seats: 3,
    ),
  ].obs;

  Color get headerColor =>
      isOnline.value ? AppColors.green : Colors.blueGrey.shade800;

  void toggleOnline() {
    isOnline.value = !isOnline.value;
  }

  void selectVehicle(int index) {
    selectedVehicle.value = index;
  }

  void selectTimePill(int index) {
    selectedTimePill.value = index;
  }

  void acceptRequest(RideRequest req) {
    activeRide.value = req;
    incomingRequests.removeWhere((item) => item.id == req.id);
    Get.snackbar(
      "Ride Accepted",
      "Accepted ${req.riderName}'s ${req.type} request.",
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void cancelRequest(RideRequest req) {
    incomingRequests.removeWhere((item) => item.id == req.id);
    Get.snackbar(
      "Request Cancelled",
      "Cancelled ${req.riderName}'s ${req.type} request.",
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}