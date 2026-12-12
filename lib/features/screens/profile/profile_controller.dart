import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/storage_service.dart';
import '../auth/auth_controller.dart';
import '../auth/signup_screen.dart';

class ProfileController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  RealtimeChannel? _profileChannel;
  RealtimeChannel? _tripsCountChannel;

  // ==========================================
  // DRIVER DATA
  // ==========================================
  final driverName = "Driver".obs;
  final driverPhone = "".obs;
  final driverNid = "".obs;
  final driverRating = 4.8.obs;
  final totalTrips = 0.obs;
  final isSavingProfile = false.obs;

  // ==========================================
  // VEHICLE DATA
  // ==========================================
  final vehicleType = "".obs; // Bike, CNG, Car
  final vehicleModel = "".obs;
  final vehiclePlate = "".obs;
  final isSavingVehicle = false.obs;

  bool get hasVehicle =>
      vehicleType.value.isNotEmpty &&
      vehicleModel.value.isNotEmpty &&
      vehiclePlate.value.isNotEmpty;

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
    loadProfileFromServer();
    _subscribeToProfileRealtime();
  }

  @override
  void onClose() {
    _unsubscribeProfileRealtime();
    super.onClose();
  }

  void _subscribeToProfileRealtime() {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    _profileChannel ??= _supabase
        .channel('public:users_profile_${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'users',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: user.id,
          ),
          callback: (payload) async {
            final newRec = payload.newRecord;
            if (newRec.isNotEmpty) {
              _syncFromUser(newRec);
              await StorageService.saveUserData(newRec);
              _auth?.cachedUser.assignAll(newRec);
            }
          },
        )
        .subscribe();

    _tripsCountChannel ??= _supabase
        .channel('public:ride_requests_profile_${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'ride_requests',
          callback: (_) => loadProfileFromServer(),
        )
        .subscribe();
  }

  Future<void> _unsubscribeProfileRealtime() async {
    if (_profileChannel != null) {
      await _supabase.removeChannel(_profileChannel!);
      _profileChannel = null;
    }
    if (_tripsCountChannel != null) {
      await _supabase.removeChannel(_tripsCountChannel!);
      _tripsCountChannel = null;
    }
  }

  void _syncFromUser(Map<String, dynamic> user) {
    final name = user['name']?.toString().trim();
    final phone = user['phone']?.toString().trim() ??
        _supabase.auth.currentUser?.phone;
    final nid = user['nid']?.toString().trim();
    final vType = user['vehicle_type']?.toString().trim();
    final vModel = user['vehicle_model']?.toString().trim();
    final vPlate = user['vehicle_plate']?.toString().trim();

    if (name != null && name.isNotEmpty) driverName.value = name;
    if (phone != null && phone.isNotEmpty) driverPhone.value = phone;
    if (nid != null) driverNid.value = nid;
    if (vType != null) vehicleType.value = vType;
    if (vModel != null) vehicleModel.value = vModel;
    if (vPlate != null) vehiclePlate.value = vPlate;
  }

  /// Refreshes driver profile and completed trip count from Supabase.
  Future<void> loadProfileFromServer() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final cached = await StorageService.getUserData();
      if (cached != null) _syncFromUser(cached);

      final row = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (row != null) {
        final merged = Map<String, dynamic>.from(cached ?? {})..addAll(row);
        _syncFromUser(merged);
        await StorageService.saveUserData(merged);
        _auth?.cachedUser.assignAll(merged);
      }
    } catch (e) {
      debugPrint('[PROFILE] loadProfileFromServer failed: $e');
    }

    try {
      final completed = await _supabase
          .from('ride_requests')
          .select('id')
          .eq('driver_id', user.id)
          .eq('status', 'completed');
      totalTrips.value = completed.length;
    } catch (_) {
      // Non-fatal if driver_id column isn't queried yet.
    }
  }

  // ==========================================
  // VALIDATORS & PROFILE SAVE
  // ==========================================

  String? validateName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Name is required';
    if (v.length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  String? validateNid(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'NID is required';
    if (!RegExp(r'^(\d{10}|\d{13}|\d{17})$').hasMatch(v)) {
      return 'NID must be 10, 13, or 17 digits';
    }
    return null;
  }

  Future<bool> saveProfile({
    required String name,
    required String nid,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      Get.snackbar(
        "Not Signed In",
        "Please log in first to update your profile.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    isSavingProfile.value = true;
    try {
      final updated = await _supabase
          .from('users')
          .update({'name': name, 'nid': nid})
          .eq('id', user.id)
          .select()
          .maybeSingle();

      if (updated == null) {
        await _supabase.from('users').upsert({
          'id': user.id,
          if (user.phone != null) 'phone': user.phone,
          'name': name,
          'nid': nid,
        }).select().single();
      }

      driverName.value = name;
      driverNid.value = nid;

      final updatedCache = Map<String, dynamic>.from(_auth?.cachedUser ?? {});
      updatedCache['name'] = name;
      updatedCache['nid'] = nid;
      _auth?.cachedUser.assignAll(updatedCache);
      await StorageService.saveUserData(updatedCache);

      Get.snackbar(
        "Success",
        "Profile updated successfully.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      return true;
    } on PostgrestException catch (e) {
      Get.snackbar(
        "Update Failed",
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to update profile: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isSavingProfile.value = false;
    }
  }

  // ==========================================
  // VEHICLE SAVE (ADD / EDIT / UPDATE)
  // ==========================================

  Future<bool> saveVehicle({
    required String type,
    required String model,
    required String plate,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      Get.snackbar(
        "Not Signed In",
        "Please log in first to save vehicle details.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    isSavingVehicle.value = true;
    try {
      final updated = await _supabase
          .from('users')
          .update({
            'vehicle_type': type,
            'vehicle_model': model,
            'vehicle_plate': plate,
          })
          .eq('id', user.id)
          .select()
          .maybeSingle();

      if (updated == null) {
        await _supabase.from('users').upsert({
          'id': user.id,
          if (user.phone != null) 'phone': user.phone,
          if (driverName.value.isNotEmpty && driverName.value != 'Driver')
            'name': driverName.value,
          'vehicle_type': type,
          'vehicle_model': model,
          'vehicle_plate': plate,
        }).select().single();
      }

      await _applyLocalVehicle(type: type, model: model, plate: plate);

      Get.snackbar(
        "Success",
        "Vehicle information saved to server.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      return true;
    } on PostgrestException catch (e) {
      debugPrint('[PROFILE] saveVehicle PostgrestException: $e');
      // If vehicle columns are not in Supabase schema cache yet, still persist locally.
      if (e.code == 'PGRST204' ||
          e.message.contains('schema cache') ||
          e.message.contains('vehicle_')) {
        await _applyLocalVehicle(type: type, model: model, plate: plate);
        Get.snackbar(
          "Saved Locally Only",
          "Add vehicle_type, vehicle_model, vehicle_plate columns in Supabase SQL Editor to sync to server.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
        return true;
      }

      Get.snackbar(
        "Save Failed",
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } catch (e) {
      debugPrint('[PROFILE] saveVehicle error: $e');
      Get.snackbar(
        "Error",
        "Failed to save vehicle: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isSavingVehicle.value = false;
    }
  }

  Future<void> _applyLocalVehicle({
    required String type,
    required String model,
    required String plate,
  }) async {
    vehicleType.value = type;
    vehicleModel.value = model;
    vehiclePlate.value = plate;

    final updatedCache = Map<String, dynamic>.from(_auth?.cachedUser ?? {});
    updatedCache['vehicle_type'] = type;
    updatedCache['vehicle_model'] = model;
    updatedCache['vehicle_plate'] = plate;
    _auth?.cachedUser.assignAll(updatedCache);
    await StorageService.saveUserData(updatedCache);
  }

  // ==========================================
  // LOGOUT
  // ==========================================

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

    if (shouldLogout != true) return;

    if (_auth != null) {
      await _auth!.logout();
    } else {
      await _supabase.auth.signOut();
      await StorageService.clear();
      Get.offAll(() => const SignupScreen());
      Get.snackbar(
        'Logged Out',
        'You have been logged out safely.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
