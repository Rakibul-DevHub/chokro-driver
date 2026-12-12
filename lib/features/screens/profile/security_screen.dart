import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../theme.dart';
import 'profile_controller.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _shareLiveLocation = true;
  bool _requireRidePin = false;
  bool _loginAlerts = true;

  @override
  Widget build(BuildContext context) {
    final profile = Get.find<ProfileController>();
    final currentUser = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: const Text(
          "Security & Privacy",
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Verification Status Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Obx(() {
              final hasNid = profile.driverNid.value.isNotEmpty;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Account Verification",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildStatusRow(
                    icon: Icons.phone_android,
                    title: "Mobile Number",
                    subtitle: profile.driverPhone.value,
                    verified: currentUser != null,
                    statusText: currentUser != null ? "Verified" : "Unverified",
                  ),
                  const Divider(height: 24),
                  _buildStatusRow(
                    icon: Icons.badge_outlined,
                    title: "National ID (NID)",
                    subtitle: hasNid
                        ? profile.driverNid.value
                        : "Add your 10, 13, or 17 digit NID",
                    verified: hasNid,
                    statusText: hasNid ? "Saved" : "Missing",
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 20),

          // Privacy & Trip Safety Controls
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: const Text(
                    "Share Live Location During Trips",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    "Allows riders to track your route while a trip is active",
                    style: TextStyle(fontSize: 12),
                  ),
                  activeThumbColor: AppColors.primaryBlue,
                  value: _shareLiveLocation,
                  onChanged: (val) => setState(() => _shareLiveLocation = val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.pin_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: const Text(
                    "Trip Start PIN Verification",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    "Confirm rider PIN before starting a trip",
                    style: TextStyle(fontSize: 12),
                  ),
                  activeThumbColor: AppColors.primaryBlue,
                  value: _requireRidePin,
                  onChanged: (val) => setState(() => _requireRidePin = val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: const Text(
                    "New Login Alerts",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    "Notify when your account signs in on a new device",
                    style: TextStyle(fontSize: 12),
                  ),
                  activeThumbColor: AppColors.primaryBlue,
                  value: _loginAlerts,
                  onChanged: (val) => setState(() => _loginAlerts = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sign Out Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: profile.logout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                "Sign Out of This Device",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool verified,
    required String statusText,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryBlue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: verified ? Colors.green.shade50 : Colors.orange.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            statusText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: verified ? Colors.green.shade700 : Colors.orange.shade800,
            ),
          ),
        ),
      ],
    );
  }
}
