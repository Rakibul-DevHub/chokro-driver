import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../theme.dart';

/// Represents a rider's trip request from the Supabase `ride_requests` table.
class RideRequest {
  final String id;
  final String userId;
  final String? driverId;
  final String rideType; // 'carpooling' | 'ride_share' | 'intercity'
  final String? poolType; // 'single_day' | 'full_month' | null
  final String? vehicleType; // 'bike' | 'cng' | 'car' | null
  final bool womenOnly;
  final String pickupLocation;
  final String dropoffLocation;
  final String startDate;
  final String? endDate;
  final String? morningPickupTime;
  final String? eveningPickupTime;
  final String status;
  final String? createdAt;
  final String riderName;
  final String? riderPhone;

  RideRequest({
    required this.id,
    required this.userId,
    this.driverId,
    required this.rideType,
    this.poolType,
    this.vehicleType,
    required this.womenOnly,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.startDate,
    this.endDate,
    this.morningPickupTime,
    this.eveningPickupTime,
    required this.status,
    this.createdAt,
    this.riderName = 'Rider',
    this.riderPhone,
  });

  factory RideRequest.fromJson(
    Map<String, dynamic> json, {
    String? riderName,
    String? riderPhone,
  }) {
    return RideRequest(
      id: json['id'].toString(),
      userId: (json['user_id'] ?? '').toString(),
      driverId: json['driver_id']?.toString(),
      rideType: (json['ride_type'] ?? 'ride_share').toString(),
      poolType: json['pool_type']?.toString(),
      vehicleType: json['vehicle_type']?.toString(),
      womenOnly: json['women_only'] as bool? ?? false,
      pickupLocation: (json['pickup_location'] ?? '').toString(),
      dropoffLocation: (json['dropoff_location'] ?? '').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      endDate: json['end_date']?.toString(),
      morningPickupTime: json['morning_pickup_time']?.toString(),
      eveningPickupTime: json['evening_pickup_time']?.toString(),
      status: (json['status'] ?? 'searching').toString(),
      createdAt: json['created_at']?.toString(),
      riderName: (riderName != null && riderName.trim().isNotEmpty)
          ? riderName.trim()
          : 'Rider',
      riderPhone: riderPhone,
    );
  }

  String get displayRideType {
    switch (rideType.toLowerCase()) {
      case 'carpooling':
        return 'Carpooling';
      case 'intercity':
        return 'Intercity';
      case 'ride_share':
      case 'ride-share':
      default:
        return 'Ride-Share';
    }
  }

  String? get displayVehicleType {
    switch (vehicleType?.toLowerCase()) {
      case 'bike':
        return 'Bike';
      case 'cng':
        return 'CNG';
      case 'car':
        return 'Car';
      default:
        return vehicleType;
    }
  }

  String? get displayPoolType {
    switch (poolType?.toLowerCase()) {
      case 'full_month':
        return 'Full Month';
      case 'single_day':
        return 'Single Day';
      default:
        return poolType;
    }
  }

  String get formattedStartDate {
    final parsed = DateTime.tryParse(startDate);
    if (parsed == null) return startDate;
    return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
  }

  RideRequest copyWith({
    String? status,
    String? driverId,
    String? riderName,
    String? riderPhone,
  }) {
    return RideRequest(
      id: id,
      userId: userId,
      driverId: driverId ?? this.driverId,
      rideType: rideType,
      poolType: poolType,
      vehicleType: vehicleType,
      womenOnly: womenOnly,
      pickupLocation: pickupLocation,
      dropoffLocation: dropoffLocation,
      startDate: startDate,
      endDate: endDate,
      morningPickupTime: morningPickupTime,
      eveningPickupTime: eveningPickupTime,
      status: status ?? this.status,
      createdAt: createdAt,
      riderName: riderName ?? this.riderName,
      riderPhone: riderPhone ?? this.riderPhone,
    );
  }
}

class HomeController extends GetxController {
  static const String _table = 'ride_requests';

  final SupabaseClient _supabase = Supabase.instance.client;
  RealtimeChannel? _requestsChannel;
  Timer? _fallbackPollTimer;

  final isOnline = false.obs;
  final isRealtimeConnected = false.obs;
  final selectedVehicle = 0.obs;
  final selectedTimePill = 0.obs;
  final farePerSeat = 150.obs;

  final isLoadingRequests = false.obs;
  final errorMessage = ''.obs;
  final acceptingRequestId = RxnString();
  final isUpdatingActiveRide = false.obs;
  final skippedCount = 0.obs;
  final Set<String> _skippedRequestIds = <String>{};
  final activeRide = Rxn<RideRequest>();
  final incomingRequests = <RideRequest>[].obs;

  Color get headerColor =>
      isOnline.value ? AppColors.green : Colors.blueGrey.shade800;

  @override
  void onInit() {
    super.onInit();
    _loadActiveRide();
  }

  @override
  void onClose() {
    _unsubscribeFromRequests();
    super.onClose();
  }

  Future<void> _loadActiveRide() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) return;
    try {
      final row = await _supabase
          .from(_table)
          .select()
          .eq('driver_id', currentUser.id)
          .inFilter('status', ['accepted', 'ongoing'])
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (row == null) {
        activeRide.value = null;
        return;
      }

      final req = RideRequest.fromJson(row);
      activeRide.value = req;
      await _enrichActiveRideRiderInfo(req);
    } catch (e) {
      debugPrint('[HOME] _loadActiveRide skipped: $e');
    }
  }

  Future<void> _enrichActiveRideRiderInfo(RideRequest req) async {
    if (req.userId.isEmpty) return;
    try {
      final user = await _supabase
          .from('users')
          .select('id, name, phone')
          .eq('id', req.userId)
          .maybeSingle();
      if (user != null && activeRide.value?.id == req.id) {
        activeRide.value = req.copyWith(
          riderName: (user['name']?.toString().trim().isNotEmpty ?? false)
              ? user['name'].toString().trim()
              : req.riderName,
          riderPhone: user['phone']?.toString() ?? req.riderPhone,
        );
      }
    } catch (_) {}
  }

  Future<void> toggleOnline() async {
    isOnline.value = !isOnline.value;
    if (isOnline.value) {
      await fetchRideRequests();
      _subscribeToRequests();
    } else {
      await _unsubscribeFromRequests();
    }
  }

  void selectVehicle(int index) {
    selectedVehicle.value = index;
  }

  void selectTimePill(int index) {
    selectedTimePill.value = index;
  }

  /// Fetches pending (`status = 'searching'`) ride requests from Supabase.
  Future<void> fetchRideRequests() async {
    isLoadingRequests.value = true;
    errorMessage.value = '';

    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      incomingRequests.clear();
      errorMessage.value =
          'You are not signed in to Supabase. Please log in with OTP first.';
      isLoadingRequests.value = false;
      return;
    }

    try {
      final rows = await _supabase
          .from(_table)
          .select()
          .eq('status', 'searching')
          .order('created_at', ascending: false);

      debugPrint(
        '[HOME] driver=${currentUser.id} fetched ${rows.length} searching requests',
      );

      final userIds = rows
          .map((r) => r['user_id']?.toString())
          .whereType<String>()
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      final Map<String, Map<String, dynamic>> usersById = {};
      if (userIds.isNotEmpty) {
        try {
          final userRows = await _supabase
              .from('users')
              .select('id, name, phone')
              .inFilter('id', userIds);
          for (final u in userRows) {
            final id = u['id']?.toString();
            if (id != null) {
              usersById[id] = u;
            }
          }
        } catch (e) {
          // Best-effort lookup; RLS on `users` may restrict reading other profiles.
          debugPrint('[HOME] users lookup skipped: $e');
        }
      }

      incomingRequests.value = rows
          .where((row) => !_skippedRequestIds.contains(row['id']?.toString()))
          .map((row) {
        final uid = row['user_id']?.toString();
        final user = uid != null ? usersById[uid] : null;
        return RideRequest.fromJson(
          row,
          riderName: user?['name']?.toString(),
          riderPhone: user?['phone']?.toString(),
        );
      }).toList();
    } on PostgrestException catch (e) {
      debugPrint('[HOME] fetchRideRequests PostgrestException: $e');
      errorMessage.value = e.message;
    } catch (e) {
      debugPrint('[HOME] fetchRideRequests error: $e');
      errorMessage.value = 'Could not load ride requests from server.';
    } finally {
      isLoadingRequests.value = false;
    }
  }

  void _subscribeToRequests() {
    if (_requestsChannel != null) return;

    _requestsChannel = _supabase
        .channel('public:ride_requests')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: _table,
          callback: _handleRealtimeChange,
        )
        .subscribe((status, error) {
      debugPrint('[REALTIME] status=$status error=$error');
      isRealtimeConnected.value =
          status == RealtimeSubscribeStatus.subscribed;
    });

    // Fallback poll only when Realtime is not connected.
    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (isOnline.value && !isRealtimeConnected.value) {
        fetchRideRequests();
      }
    });
  }

  void _handleRealtimeChange(PostgresChangePayload payload) {
    final event = payload.eventType;
    final newRec = payload.newRecord;
    final oldRec = payload.oldRecord;

    // Keep activeRide synced in real time (e.g. if rider cancels).
    final currentActive = activeRide.value;
    if (currentActive != null) {
      final changedId = (newRec['id'] ?? oldRec['id'])?.toString();
      if (changedId == currentActive.id) {
        if (event == PostgresChangeEvent.delete) {
          activeRide.value = null;
        } else {
          final updatedStatus = newRec['status']?.toString();
          if (updatedStatus == 'completed' ||
              updatedStatus == 'canceled' ||
              updatedStatus == 'searching') {
            activeRide.value = null;
          } else if (updatedStatus != null) {
            activeRide.value = currentActive.copyWith(status: updatedStatus);
          }
        }
      }
    }

    if (!isOnline.value) return;

    if (event == PostgresChangeEvent.delete) {
      final id = oldRec['id']?.toString();
      if (id != null) {
        incomingRequests.removeWhere((r) => r.id == id);
      }
      return;
    }

    if (newRec.isEmpty) {
      fetchRideRequests();
      return;
    }

    final id = newRec['id']?.toString();
    final status = newRec['status']?.toString();
    if (id == null) return;

    if (status == 'searching') {
      if (_skippedRequestIds.contains(id)) return;
      final req = RideRequest.fromJson(newRec);
      final idx = incomingRequests.indexWhere((r) => r.id == id);
      if (idx == -1) {
        incomingRequests.insert(0, req);
      } else {
        incomingRequests[idx] = req;
      }
      _enrichRiderInfo(req);
    } else {
      incomingRequests.removeWhere((r) => r.id == id);
    }
  }

  Future<void> _enrichRiderInfo(RideRequest req) async {
    if (req.userId.isEmpty) return;
    try {
      final user = await _supabase
          .from('users')
          .select('id, name, phone')
          .eq('id', req.userId)
          .maybeSingle();
      if (user == null) return;

      final idx = incomingRequests.indexWhere((r) => r.id == req.id);
      if (idx != -1) {
        final current = incomingRequests[idx];
        incomingRequests[idx] = RideRequest(
          id: current.id,
          userId: current.userId,
          rideType: current.rideType,
          poolType: current.poolType,
          vehicleType: current.vehicleType,
          womenOnly: current.womenOnly,
          pickupLocation: current.pickupLocation,
          dropoffLocation: current.dropoffLocation,
          startDate: current.startDate,
          endDate: current.endDate,
          morningPickupTime: current.morningPickupTime,
          eveningPickupTime: current.eveningPickupTime,
          status: current.status,
          createdAt: current.createdAt,
          riderName: (user['name']?.toString().trim().isNotEmpty ?? false)
              ? user['name'].toString().trim()
              : current.riderName,
          riderPhone: user['phone']?.toString() ?? current.riderPhone,
        );
      }
    } catch (_) {
      // Best-effort lookup; RLS on `users` may restrict reading other profiles.
    }
  }

  Future<void> _unsubscribeFromRequests() async {
    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = null;
    isRealtimeConnected.value = false;
    final channel = _requestsChannel;
    if (channel != null) {
      _requestsChannel = null;
      await _supabase.removeChannel(channel);
    }
  }

  /// Marks a searching ride request as `accepted` by the current driver.
  Future<void> acceptRequest(RideRequest req) async {
    if (acceptingRequestId.value != null) return;
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      Get.snackbar(
        'Not Signed In',
        'Please log in before accepting a ride.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    acceptingRequestId.value = req.id;

    try {
      final updated = await _supabase
          .from(_table)
          .update({
            'status': 'accepted',
            'driver_id': currentUser.id,
          })
          .eq('id', req.id)
          .eq('status', 'searching')
          .select()
          .maybeSingle();

      if (updated == null) {
        Get.snackbar(
          'Unavailable',
          'This ride request is no longer available.',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await fetchRideRequests();
        return;
      }

      activeRide.value = req.copyWith(
        status: 'accepted',
        driverId: currentUser.id,
      );
      incomingRequests.removeWhere((item) => item.id == req.id);
      Get.snackbar(
        'Ride Accepted',
        'Accepted ${req.riderName}\'s ${req.displayRideType} request.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } on PostgrestException catch (e) {
      Get.snackbar(
        'Accept Failed',
        e.message,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Accept Failed',
        'Could not accept ride request. Please try again.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      acceptingRequestId.value = null;
    }
  }

  /// Skips a ride request locally and keeps it hidden across refreshes.
  void skipRequest(RideRequest req) {
    _skippedRequestIds.add(req.id);
    skippedCount.value = _skippedRequestIds.length;
    incomingRequests.removeWhere((item) => item.id == req.id);

    Get.snackbar(
      'Request Skipped',
      'Skipped ${req.riderName}\'s ${req.displayRideType} request.',
      backgroundColor: Colors.blueGrey.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      mainButton: TextButton(
        onPressed: () {
          _skippedRequestIds.remove(req.id);
          skippedCount.value = _skippedRequestIds.length;
          if (!incomingRequests.any((r) => r.id == req.id)) {
            incomingRequests.insert(0, req);
          }
          if (Get.isSnackbarOpen) Get.back();
        },
        child: const Text(
          'UNDO',
          style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  /// Clears locally skipped request IDs and reloads searching requests.
  Future<void> clearSkippedRequests() async {
    _skippedRequestIds.clear();
    skippedCount.value = 0;
    await fetchRideRequests();
  }

  /// Updates the active ride's status in Supabase (`ongoing`, `completed`, etc.).
  Future<void> _updateActiveRideStatus(
    String newStatus, {
    bool clearDriver = false,
    bool clearWhenDone = false,
    String? successTitle,
    String? successMessage,
  }) async {
    final current = activeRide.value;
    if (current == null || isUpdatingActiveRide.value) return;

    isUpdatingActiveRide.value = true;
    try {
      final payload = <String, dynamic>{'status': newStatus};
      if (clearDriver) {
        payload['driver_id'] = null;
      }

      await _supabase
          .from(_table)
          .update(payload)
          .eq('id', current.id);

      if (clearWhenDone) {
        activeRide.value = null;
        if (isOnline.value) {
          await fetchRideRequests();
        }
      } else {
        activeRide.value = current.copyWith(status: newStatus);
      }

      if (successTitle != null && successMessage != null) {
        Get.snackbar(
          successTitle,
          successMessage,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on PostgrestException catch (e) {
      Get.snackbar(
        'Update Failed',
        e.message,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'Update Failed',
        'Could not update ride status. Please try again.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUpdatingActiveRide.value = false;
    }
  }

  Future<void> startActiveRide() => _updateActiveRideStatus(
        'ongoing',
        successTitle: 'Ride Started',
        successMessage: 'Trip is now ongoing.',
      );

  Future<void> completeActiveRide() => _updateActiveRideStatus(
        'completed',
        clearWhenDone: true,
        successTitle: 'Ride Completed',
        successMessage: 'Trip marked as completed.',
      );

  Future<void> cancelActiveRide() {
    final current = activeRide.value;
    final releaseToPool = current?.status == 'accepted';
    final nextStatus = releaseToPool ? 'searching' : 'canceled';
    return _updateActiveRideStatus(
      nextStatus,
      clearDriver: releaseToPool,
      clearWhenDone: true,
      successTitle: 'Ride Cancelled',
      successMessage: releaseToPool
          ? 'Request released back to searching.'
          : 'Ride marked as canceled.',
    );
  }

  /// Backwards-compatible alias for skipping a ride request.
  void cancelRequest(RideRequest req) => skipRequest(req);
}
