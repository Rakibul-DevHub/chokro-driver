import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class IncomeController extends GetxController {
  static const String _table = 'ride_requests';

  final SupabaseClient _supabase = Supabase.instance.client;
  RealtimeChannel? _incomeChannel;
  Timer? _fallbackPollTimer;

  final isLoading = false.obs;
  final isRealtimeConnected = false.obs;
  final errorMessage = ''.obs;
  final currentBalance = 0.0.obs;

  final incomeHistory = <Map<String, String>>[].obs;

  /// Total sum of all ride values in [incomeHistory].
  double get totalRideValue => incomeHistory.fold<double>(
        0.0,
        (sum, item) => sum + (double.tryParse(item['amount'] ?? '') ?? 0.0),
      );

  @override
  void onInit() {
    super.onInit();
    fetchIncomeHistory();
    _subscribeToIncome();
  }

  @override
  void onClose() {
    _unsubscribeFromIncome();
    super.onClose();
  }

  /// Loads completed rides for the signed-in driver from Supabase.
  Future<void> fetchIncomeHistory() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      incomeHistory.clear();
      currentBalance.value = 0.0;
      errorMessage.value =
          'You are not signed in to Supabase. Please log in first.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final rows = await _supabase
          .from(_table)
          .select()
          .eq('driver_id', currentUser.id)
          .eq('status', 'completed')
          .order('created_at', ascending: false);

      final userIds = rows
          .map((r) => r['user_id']?.toString())
          .whereType<String>()
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      final Map<String, String> namesById = {};
      if (userIds.isNotEmpty) {
        try {
          final userRows = await _supabase
              .from('users')
              .select('id, name')
              .inFilter('id', userIds);
          for (final u in userRows) {
            final id = u['id']?.toString();
            final name = u['name']?.toString().trim();
            if (id != null && name != null && name.isNotEmpty) {
              namesById[id] = name;
            }
          }
        } catch (_) {}
      }

      final parsed = <Map<String, String>>[];
      for (final row in rows) {
        final rawFare = row['fare'] ?? row['amount'] ?? row['price'];
        if (rawFare == null) continue;
        final amountVal = (rawFare is num)
            ? rawFare.toDouble()
            : (double.tryParse(rawFare.toString()) ?? 0.0);
        if (amountVal <= 0) continue;

        final uid = row['user_id']?.toString();
        final riderName = (uid != null ? namesById[uid] : null) ?? 'Rider';
        final rideType = _formatRideType(row['ride_type']?.toString());
        final vehicle = _formatVehicleType(row['vehicle_type']?.toString());
        final typeLabel = vehicle != null ? '$rideType • $vehicle' : rideType;

        parsed.add(<String, String>{
          'name': riderName,
          'type': typeLabel,
          'time': _formatTimestamp(
            row['created_at']?.toString() ?? row['start_date']?.toString(),
          ),
          'amount': amountVal.toStringAsFixed(2),
        });
      }

      incomeHistory.value = parsed;
      currentBalance.value = totalRideValue;
    } on PostgrestException catch (e) {
      debugPrint('[INCOME] fetchIncomeHistory PostgrestException: $e');
      errorMessage.value = e.message;
    } catch (e) {
      debugPrint('[INCOME] fetchIncomeHistory error: $e');
      errorMessage.value = 'Could not load earnings from server.';
    } finally {
      isLoading.value = false;
    }
  }

  void _subscribeToIncome() {
    if (_incomeChannel != null) return;

    _incomeChannel = _supabase
        .channel('public:ride_requests_income')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: _table,
          callback: (_) {
            fetchIncomeHistory();
          },
        )
        .subscribe((status, error) {
      debugPrint('[INCOME REALTIME] status=$status error=$error');
      isRealtimeConnected.value =
          status == RealtimeSubscribeStatus.subscribed;
    });

    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!isRealtimeConnected.value) {
        fetchIncomeHistory();
      }
    });
  }

  Future<void> _unsubscribeFromIncome() async {
    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = null;
    isRealtimeConnected.value = false;
    final channel = _incomeChannel;
    if (channel != null) {
      _incomeChannel = null;
      await _supabase.removeChannel(channel);
    }
  }

  String _formatRideType(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'carpooling':
        return 'Carpooling';
      case 'intercity':
        return 'Intercity';
      default:
        return 'Ride-Share';
    }
  }

  String? _formatVehicleType(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'bike':
        return 'Bike';
      case 'cng':
        return 'CNG';
      case 'car':
        return 'Car';
      default:
        return null;
    }
  }

  String _formatTimestamp(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    final date =
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute.toString().padLeft(2, '0');
    return '$date $hour12:$min $amPm';
  }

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
}
