import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme.dart';
import '../home/home_controller.dart';
import 'trip_controller.dart';

class TripScreen extends StatelessWidget {
  const TripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(TripController());

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "My Trips",
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                Icons.circle,
                size: 10,
                color: c.isRealtimeConnected.value
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
          ),
          IconButton(
            onPressed: c.fetchTrips,
            icon: const Icon(Icons.refresh, color: AppColors.textDark),
            tooltip: "Refresh trips",
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: c.fetchTrips,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==========================================
              // 1. LIVE STATS CARDS
              // ==========================================
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        value: Text(
                          "${c.totalTripsCount}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        label: "Total Trips",
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        value: Text(
                          "${c.completedCount}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        label: "Completed",
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        value: Text(
                          "${c.activeCount}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        label: "Active Now",
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ==========================================
              // 2. RUNNING RIDE & PASSENGERS
              // ==========================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.directions_car,
                                color: Colors.red, size: 20),
                            SizedBox(width: 8),
                            Text(
                              "Running Ride & Passengers",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Obx(
                          () => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: c.activeTrips.isNotEmpty
                                  ? AppColors.primaryBlue
                                  : Colors.grey,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              c.activeTrips.isNotEmpty ? "Active" : "Idle",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Obx(() {
                      final active = c.activeTrips;
                      if (active.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 10),
                            child: Text(
                              "No active passengers currently.",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: active
                            .map((trip) => _buildTripItem(trip, isLast: trip == active.last))
                            .toList(),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ==========================================
              // 3. TRIP HISTORY (REALTIME)
              // ==========================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.history,
                            color: AppColors.primaryBlue, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Trip History",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Filter chips
                    Obx(
                      () => Wrap(
                        spacing: 8,
                        children: [
                          _buildFilterChip(c, 'all', 'All'),
                          _buildFilterChip(c, 'completed', 'Completed'),
                          _buildFilterChip(c, 'canceled', 'Canceled'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Obx(() {
                      if (c.isLoading.value && c.allTrips.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (c.errorMessage.value.isNotEmpty &&
                          c.allTrips.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            children: [
                              Text(
                                c.errorMessage.value,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: c.fetchTrips,
                                icon: const Icon(Icons.refresh, size: 16),
                                label: const Text("Retry"),
                              ),
                            ],
                          ),
                        );
                      }

                      final trips = c.filteredHistoryTrips;
                      if (trips.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              "No trip history yet.",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: trips
                            .map((trip) => _buildTripItem(trip, isLast: trip == trips.last))
                            .toList(),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(TripController c, String value, String label) {
    final isSelected = c.selectedFilter.value == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isSelected ? Colors.white : Colors.grey.shade700,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primaryBlue,
      backgroundColor: Colors.grey.shade100,
      onSelected: (_) => c.setFilter(value),
    );
  }

  Widget _buildTripItem(RideRequest trip, {required bool isLast}) {
    Color statusBg;
    Color statusText;

    switch (trip.status) {
      case 'completed':
        statusBg = Colors.green.shade50;
        statusText = Colors.green.shade700;
        break;
      case 'canceled':
        statusBg = Colors.red.shade50;
        statusText = Colors.red.shade700;
        break;
      case 'ongoing':
        statusBg = Colors.orange.shade50;
        statusText = Colors.orange.shade800;
        break;
      case 'accepted':
      default:
        statusBg = Colors.blue.shade50;
        statusText = AppColors.primaryBlue;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "${trip.displayRideType}${trip.displayVehicleType != null ? ' • ${trip.displayVehicleType}' : ''}",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                trip.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: statusText,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          trip.riderName +
              ((trip.riderPhone != null && trip.riderPhone!.isNotEmpty)
                  ? " • ${trip.riderPhone}"
                  : ""),
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "From: ${trip.pickupLocation}",
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          "To: ${trip.dropoffLocation}",
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 6),
        Text(
          trip.formattedStartDate +
              (trip.morningPickupTime != null
                  ? " • ${trip.morningPickupTime}"
                  : "") +
              (trip.eveningPickupTime != null
                  ? " & ${trip.eveningPickupTime}"
                  : ""),
          style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
        ),
        if (!isLast) const Divider(height: 24),
      ],
    );
  }

  Widget _buildStatCard({required Widget value, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          value,
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
