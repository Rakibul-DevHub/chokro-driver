import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../home/home_controller.dart';

/// Manages live active trips and trip history from Supabase `ride_requests`.
class TripController extends GetxController {
  static const String _table = 'ride_requests';
  static const List<String> _tripStatuses = [
    'accepted',
    'ongoing',
    'completed',
    'canceled',
  ];

  final SupabaseClient _supabase = Supabase.instance.client;
  RealtimeChannel? _tripsChannel;
  Timer? _fallbackPollTimer;

  final isLoading = false.obs;
  final isRealtimeConnected = false.obs;
  final errorMessage = ''.obs;
  final selectedFilter = 'all'.obs; // 'all' | 'completed' | 'canceled'

  final allTrips = <RideRequest>[].obs;

  List<RideRequest> get activeTrips => allTrips
      .where((t) => t.status == 'accepted' || t.status == 'ongoing')
      .toList();

  List<RideRequest> get historyTrips => allTrips
      .where((t) => t.status == 'completed' || t.status == 'canceled')
      .toList();

  List<RideRequest> get filteredHistoryTrips {
    switch (selectedFilter.value) {
      case 'completed':
        return historyTrips.where((t) => t.status == 'completed').toList();
      case 'canceled':
        return historyTrips.where((t) => t.status == 'canceled').toList();
      default:
        return historyTrips;
    }
  }

  int get totalTripsCount => allTrips.length;
  int get completedCount =>
      allTrips.where((t) => t.status == 'completed').length;
  int get activeCount => activeTrips.length;

  @override
  void onInit() {
    super.onInit();
    fetchTrips();
    _subscribeToTrips();
  }

  @override
  void onClose() {
    _unsubscribeFromTrips();
    super.onClose();
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  /// Loads active and historical trips from Supabase `ride_requests`.
  Future<void> fetchTrips() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      allTrips.clear();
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
          .inFilter('status', _tripStatuses)
          .order('created_at', ascending: false);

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
          debugPrint('[TRIP] users lookup skipped: $e');
        }
      }

      allTrips.value = rows.map((row) {
        final uid = row['user_id']?.toString();
        final user = uid != null ? usersById[uid] : null;
        return RideRequest.fromJson(
          row,
          riderName: user?['name']?.toString(),
          riderPhone: user?['phone']?.toString(),
        );
      }).toList();
    } on PostgrestException catch (e) {
      debugPrint('[TRIP] fetchTrips PostgrestException: $e');
      errorMessage.value = e.message;
    } catch (e) {
      debugPrint('[TRIP] fetchTrips error: $e');
      errorMessage.value = 'Could not load trip history from server.';
    } finally {
      isLoading.value = false;
    }
  }

  void _subscribeToTrips() {
    if (_tripsChannel != null) return;

    _tripsChannel = _supabase
        .channel('public:ride_requests_trips')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: _table,
          callback: (_) {
            fetchTrips();
          },
        )
        .subscribe((status, error) {
      debugPrint('[TRIP REALTIME] status=$status error=$error');
      isRealtimeConnected.value =
          status == RealtimeSubscribeStatus.subscribed;
    });

    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!isRealtimeConnected.value) {
        fetchTrips();
      }
    });
  }

  Future<void> _unsubscribeFromTrips() async {
    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = null;
    isRealtimeConnected.value = false;
    final channel = _tripsChannel;
    if (channel != null) {
      _tripsChannel = null;
      await _supabase.removeChannel(channel);
    }
  }
}
