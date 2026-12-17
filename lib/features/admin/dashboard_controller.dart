import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:get/get.dart';

import 'dashboard_models.dart';

class DashboardController extends GetxController {
  final RxBool isLoading = RxBool(true);
  final RxnString errorMessage = RxnString();

  final RxInt todayRevenue = RxInt(0);
  final RxInt ticketsSoldToday = RxInt(0);
  final RxInt pendingOrderCount = RxInt(0);
  final RxList<DailySales> weeklySales = RxList<DailySales>([]);
  final RxList<ShowingOccupancy> todayShowings = RxList<ShowingOccupancy>([]);
  final RxList<RecentOrder> recentOrders = RxList<RecentOrder>([]);

  Timer? _refreshTimer;

  /// Kursi terisi dibagi kapasitas, dari semua penayangan hari ini.
  int get occupancyPercent {
    final capacity = todayShowings.fold<int>(
      0,
      (total, showing) => total + showing.capacity,
    );
    final sold = todayShowings.fold<int>(
      0,
      (total, showing) => total + showing.sold,
    );
    return capacity == 0 ? 0 : (sold * 100 / capacity).round();
  }

  @override
  void onInit() {
    super.onInit();
    load();
    // Angka dashboard diperbarui diam-diam tiap 30 detik.
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => load(showLoading: false),
    );
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  Future<void> load({bool showLoading = true}) async {
    if (showLoading) {
      isLoading.value = true;
      errorMessage.value = null;
    }
    try {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final tomorrowStart = DateTime(now.year, now.month, now.day + 1);
      final weekStart = DateTime(now.year, now.month, now.day - 6);

      final (paidOrders, pendingCount, showings, recent) = await (
        _fetchPaidOrders(weekStart, tomorrowStart),
        _fetchPendingCount(now),
        _fetchTodayShowings(todayStart, tomorrowStart),
        _fetchRecentOrders(now),
      ).wait;

      _applySales(paidOrders, todayStart, weekStart);
      pendingOrderCount.value = pendingCount;
      todayShowings.assignAll(showings);
      recentOrders.assignAll(recent);
    } catch (exception) {
      debugPrint('DashboardController: $exception');
      if (showLoading) {
        errorMessage.value =
            'Gagal memuat dashboard. Periksa koneksi lalu coba lagi.';
      }
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  // ── Pengambilan data ───────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> _fetchPaidOrders(
    DateTime from,
    DateTime until,
  ) async {
    return await supabase
        .from('orders')
        .select('total_amount, paid_at, order_seats(id)')
        .eq('status', 'paid')
        .gte('paid_at', from.toUtc().toIso8601String())
        .lt('paid_at', until.toUtc().toIso8601String());
  }

  Future<int> _fetchPendingCount(DateTime now) async {
    final rows = await supabase
        .from('orders')
        .select('id')
        .eq('status', 'pending')
        .gt('expires_at', now.toUtc().toIso8601String());
    return rows.length;
  }

  Future<List<ShowingOccupancy>> _fetchTodayShowings(
    DateTime from,
    DateTime until,
  ) async {
    final showtimeRows = await supabase
        .from('showtimes')
        .select('id, starts_at, movies(title), studios(name)')
        .gte('starts_at', from.toUtc().toIso8601String())
        .lt('starts_at', until.toUtc().toIso8601String())
        .order('starts_at');
    if (showtimeRows.isEmpty) return [];

    final statRows = await supabase
        .from('showtime_stats')
        .select('showtime_id, capacity, sold')
        .inFilter(
          'showtime_id',
          showtimeRows.map((row) => row['id'] as int).toList(),
        );
    final statsByShowtimeId = {
      for (final row in statRows) row['showtime_id'] as int: row,
    };

    return [
      for (final row in showtimeRows)
        ShowingOccupancy(
          movieTitle: (row['movies'] as Map?)?['title'] as String? ?? '-',
          studioName: (row['studios'] as Map?)?['name'] as String? ?? '-',
          startsAt: DateTime.parse(row['starts_at'] as String).toLocal(),
          sold: (statsByShowtimeId[row['id']]?['sold'] as num?)?.toInt() ?? 0,
          capacity:
              (statsByShowtimeId[row['id']]?['capacity'] as num?)?.toInt() ?? 0,
        ),
    ];
  }

  Future<List<RecentOrder>> _fetchRecentOrders(DateTime now) async {
    final rows = await supabase
        .from('orders')
        .select(
          'booking_code, status, total_amount, expires_at, '
          'showtimes(movies(title)), order_seats(seats(row_label, seat_number))',
        )
        .order('created_at', ascending: false)
        .limit(5);

    return [
      for (final row in rows)
        RecentOrder(
          bookingCode: row['booking_code'] as String,
          movieTitle:
              ((row['showtimes'] as Map?)?['movies'] as Map?)?['title']
                  as String? ??
              '-',
          seatLabels: _seatLabels(row['order_seats'] as List?),
          totalAmount: (row['total_amount'] as num).toInt(),
          status: _effectiveStatus(row, now),
        ),
    ];
  }

  // ── Pengolahan ─────────────────────────────────────────────────────

  List<String> _seatLabels(List? orderSeats) {
    final labels = [
      for (final orderSeat in orderSeats ?? const [])
        if ((orderSeat as Map)['seats'] is Map)
          '${(orderSeat['seats'] as Map)['row_label']}'
              '${(orderSeat['seats'] as Map)['seat_number']}',
    ]..sort();
    return labels;
  }

  /// Pesanan pending yang waktunya habis ditampilkan sebagai kedaluwarsa.
  String _effectiveStatus(Map<String, dynamic> row, DateTime now) {
    final status = row['status'] as String;
    final expiresAt = DateTime.parse(row['expires_at'] as String);
    return status == 'pending' && expiresAt.isBefore(now) ? 'expired' : status;
  }

  void _applySales(
    List<Map<String, dynamic>> paidOrders,
    DateTime todayStart,
    DateTime weekStart,
  ) {
    final revenueByDay = <DateTime, int>{};
    var revenueToday = 0;
    var ticketsToday = 0;

    for (final row in paidOrders) {
      final paidAt = DateTime.parse(row['paid_at'] as String).toLocal();
      final day = DateTime(paidAt.year, paidAt.month, paidAt.day);
      final amount = (row['total_amount'] as num).toInt();
      revenueByDay[day] = (revenueByDay[day] ?? 0) + amount;
      if (day == todayStart) {
        revenueToday += amount;
        ticketsToday += (row['order_seats'] as List).length;
      }
    }

    todayRevenue.value = revenueToday;
    ticketsSoldToday.value = ticketsToday;
    weeklySales.assignAll(
      List.generate(7, (index) {
        final day = DateTime(
          weekStart.year,
          weekStart.month,
          weekStart.day + index,
        );
        return DailySales(date: day, revenue: revenueByDay[day] ?? 0);
      }),
    );
  }
}
