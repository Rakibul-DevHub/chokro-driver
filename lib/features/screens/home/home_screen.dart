import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme.dart';
import '../../../widget/custom_button.dart';
import '../../../widget/service_card.dart';
import 'home_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(HomeController());

    return SingleChildScrollView(
      child: Column(
        children: [
          // ==========================================
          // TOP HEADER + RADAR CARD (color reacts to online)
          // ==========================================
          Obx(() {
            final bg = c.headerColor;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              decoration: BoxDecoration(
                color: bg,
                borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text("Chokro-Driver",
                              style: TextStyle(color: Colors.white)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.motorcycle,
                                    color: Colors.white, size: 12),
                              ],
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Good morning, sda!",
                        style: TextStyle(color: Colors.white70)),
                  ),
                  const SizedBox(height: 24),

                  // Radar Card
                  Column(
                    children: [
                      Container(
                        height: 90,
                        width: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                          Border.all(color: Colors.white24, width: 1),
                        ),
                        child: Center(
                          child: Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border:
                              Border.all(color: Colors.white38, width: 1),
                            ),
                            child: const Center(
                              child: Icon(Icons.directions_car,
                                  color: Colors.white, size: 28),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        c.isOnline.value
                            ? "You are ONLINE"
                            : "You are OFFLINE",
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        c.isOnline.value
                            ? "Riders can see your route"
                            : "Post route and go online",
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: c.toggleOnline,
                          icon: Icon(
                            c.isOnline.value
                                ? Icons.power_settings_new
                                : Icons.flash_on,
                            color: c.isOnline.value
                                ? Colors.red
                                : Colors.orange,
                          ),
                          label: Text(
                            c.isOnline.value ? "Go Offline" : "Go Online",
                            style: TextStyle(
                                color: bg,
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            );
          }),

          // ==========================================
          // BOTTOM FORM AREA
          // ==========================================
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Service Mode
                const Text("SELECT SERVICE MODE",
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textLight)),
                const SizedBox(height: 8),
                Obx(() => Row(
                  children: [
                    Expanded(
                      child: ServiceCard(
                        title: "Carpooling",
                        subtitle: "Same-route riders",
                        icon: Icons.people,
                        isSelected: c.selectedService.value == 0,
                        onTap: () => c.selectService(0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ServiceCard(
                        title: "Ride Share",
                        subtitle: "Direct private",
                        icon: Icons.motorcycle,
                        isSelected: c.selectedService.value == 1,
                        onTap: () => c.selectService(1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ServiceCard(
                        title: "Intercity",
                        subtitle: "Long distance",
                        icon: Icons.landscape,
                        isSelected: c.selectedService.value == 2,
                        onTap: () => c.selectService(2),
                      ),
                    ),
                  ],
                )),
                const SizedBox(height: 12),

                // Pool Type Toggles
                Obx(() => Row(
                  children: [
                    Expanded(
                      child: _buildPoolTypeCard(
                        title: "Single Day Pool",
                        icon: Icons.calendar_today,
                        isSelected: c.poolType.value == 0,
                        onTap: () => c.selectPoolType(0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPoolTypeCard(
                        title: "Full Month Regular",
                        icon: Icons.calendar_month,
                        isSelected: c.poolType.value == 1,
                        onTap: () => c.selectPoolType(1),
                      ),
                    ),
                  ],
                )),
                const SizedBox(height: 20),

                // Vehicle Selection
                const Text("Select Vehichel",
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textLight)),
                const SizedBox(height: 8),
                Obx(() => Row(
                  children: [
                    _buildVehicleCard(
                        c, 0, "Bike", Icons.motorcycle, Colors.red),
                    const SizedBox(width: 8),
                    _buildVehicleCard(c, 1, "CNG",
                        Icons.electric_rickshaw, Colors.green),
                    const SizedBox(width: 8),
                    _buildVehicleCard(
                        c, 2, "Car", Icons.directions_car, Colors.blue),
                  ],
                )),
                const SizedBox(height: 20),

                // Location Inputs
                _buildLocationField(
                  label: "START LOCATION (PICKUP)",
                  initialValue: c.startLocation.value,
                  dotColor: Colors.green,
                  onChanged: c.updateStartLocation,
                ),
                const SizedBox(height: 12),
                _buildLocationField(
                  label: "DESTINATION",
                  initialValue: c.destination.value,
                  dotColor: Colors.red,
                  onChanged: c.updateDestination,
                ),
                const SizedBox(height: 16),

                // Time Pills
                Obx(() => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildTimePill(c, "Today", index: 0),
                      _buildTimePill(c, "Tomorrow", index: 1),
                      _buildTimePill(c, "8:30 AM", index: 2),
                      _buildTimePill(c, "5:30 PM", index: 3),
                    ],
                  ),
                )),
                const SizedBox(height: 12),

                // Date / Time
                Obx(() => Row(
                  children: [
                    Expanded(
                      child: _buildDateTimeCard(
                        label: "DATE",
                        value: c.selectedDate.value,
                        icon: Icons.calendar_today,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now()
                                .add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            c.updateDate(
                                "${picked.day.toString().padLeft(2, '0')}-"
                                    "${_monthShort(picked.month)}-${picked.year}");
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDateTimeCard(
                        label: "TIME",
                        value: c.selectedTime.value,
                        icon: Icons.access_time,
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (picked != null) {
                            final h = picked.hourOfPeriod == 0
                                ? 12
                                : picked.hourOfPeriod;
                            final m = picked.minute
                                .toString()
                                .padLeft(2, '0');
                            final ap = picked.period == DayPeriod.am
                                ? "AM"
                                : "PM";
                            c.updateTime(
                                "${h.toString().padLeft(2, '0')}:$m $ap");
                          }
                        },
                      ),
                    ),
                  ],
                )),
                const SizedBox(height: 16),

                // Seats & Fare
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("AVAILABLE SEATS",
                              style:
                              TextStyle(fontSize: 10, color: Colors.grey)),
                          const SizedBox(height: 6),
                          Obx(() => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                _buildCounterBtn(
                                    Icons.remove, c.decrementSeats),
                                Text("${c.availableSeats.value}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                _buildCounterBtn(
                                    Icons.add, c.incrementSeats),
                              ],
                            ),
                          )),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("FARE PER SEAT (৳)",
                              style:
                              TextStyle(fontSize: 10, color: Colors.grey)),
                          const SizedBox(height: 6),
                          Obx(() => GestureDetector(
                            onTap: () => _showFareDialog(context, c),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                  BorderRadius.circular(12)),
                              child: Row(
                                children: [
                                  const Text("৳ ",
                                      style: TextStyle(
                                          color: AppColors.primaryBlue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                  Text("${c.farePerSeat.value}",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                ],
                              ),
                            ),
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Female Rider Toggle
                Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              color: Colors.pink.shade100,
                              shape: BoxShape.circle),
                          child: const Icon(Icons.female,
                              color: Colors.pink, size: 16),
                        ),
                        const SizedBox(width: 8),
                        const Text("শুধু নারী সহযাত্রী গ্রহণ করুন",
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87)),
                      ],
                    ),
                    Switch(
                      value: c.onlyFemale.value,
                      onChanged: c.toggleOnlyFemale,
                      activeColor: AppColors.primaryBlue,
                    )
                  ],
                )),
                const SizedBox(height: 10),

                // Post Button
                CustomButton(
                  text: "Update Route",
                  icon: Icons.send,
                  onTap: c.postRoute,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================
  String _monthShort(int month) => const [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ][month - 1];

  Widget _buildPoolTypeCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : Colors.grey.shade200,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 14,
                color: isSelected ? AppColors.primaryBlue : Colors.grey),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? AppColors.primaryBlue : Colors.grey,
                fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleCard(
      HomeController c, int index, String title, IconData icon, Color color) {
    final isSel = c.selectedVehicle.value == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => c.selectVehicle(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSel ? AppColors.greenLight : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: isSel ? AppColors.greenBorder : Colors.grey.shade200,
                width: 1.5),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSel ? AppColors.textGreen : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationField({
    required String label,
    required String initialValue,
    required Color dotColor,
    required ValueChanged<String> onChanged,
  }) {
    final textCtrl = TextEditingController(text: initialValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Icon(Icons.circle, color: dotColor, size: 12),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: textCtrl,
                  onChanged: onChanged,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 14),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimePill(HomeController c, String text, {required int index}) {
    final isActive = c.selectedTimePill.value == index;
    return GestureDetector(
      onTap: () => c.selectTimePill(index),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color:
              isActive ? AppColors.primaryBlue : Colors.grey.shade300),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? AppColors.primaryBlue : Colors.grey,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimeCard({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                Icon(icon, size: 16, color: Colors.grey),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCounterBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 16, color: Colors.black87),
      ),
    );
  }

  void _showFareDialog(BuildContext context, HomeController c) {
    final txt = TextEditingController(text: "${c.farePerSeat.value}");
    Get.dialog(
      AlertDialog(
        title: const Text("Set Fare"),
        content: TextField(
          controller: txt,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              prefixText: "৳ ", border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final v = int.tryParse(txt.text);
              if (v != null && v > 0) c.farePerSeat.value = v;
              Get.back();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}