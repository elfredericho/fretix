import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:get/get.dart';

import 'admin_order_models.dart';

class OrdersController extends GetxController {
  final RxList<AdminOrder> orders = RxList<AdminOrder>([]);
  final RxBool isLoading = RxBool(true);
  final RxnString errorMessage = RxnString();

  final RxString searchQuery = RxString('');

  /// all, pending, paid, cancelled, atau expired.
  final RxString statusFilter = RxString('all');

  /// Pesanan yang dipilih di panel kanan (layar lebar).
  final RxnString selectedCode = RxnString();

  final TextEditingController searchController = TextEditingController();

  Timer? _refreshTimer;

  List<AdminOrder> get filteredOrders {
    final query = searchQuery.value.trim().toLowerCase();
    final compactQuery = query.replaceAll(RegExp(r'[\s-]'), '');
    final filter = statusFilter.value;

    return orders.where((order) {
      final matchesStatus = filter == 'all' || order.status == filter;
      final text = order.searchText;
      final matchesQuery =
          query.isEmpty ||
          text.contains(query) ||
          (compactQuery.isNotEmpty && text.contains(compactQuery));
      return matchesStatus && matchesQuery;
    }).toList();
  }

  /// Jumlah pesanan per status (tidak terpengaruh kata pencarian).
  Map<String, int> get statusCounts {
    final counts = <String, int>{
      'all': orders.length,
      'pending': 0,
      'paid': 0,
      'cancelled': 0,
      'expired': 0,
    };
    for (final order in orders) {
      counts[order.status] = (counts[order.status] ?? 0) + 1;
    }
    return counts;
  }

  /// Pesanan terpilih; kalau tidak ada di hasil saring, yang pertama.
  AdminOrder? get selectedOrder {
    final list = filteredOrders;
    if (list.isEmpty) return null;
    final code = selectedCode.value;
    return list.where((order) => order.bookingCode == code).firstOrNull ??
        list.first;
  }

  @override
  void onInit() {
    super.onInit();
    load();
    // Data pesanan diperbarui diam-diam tiap 30 detik.
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => load(showLoading: false),
    );
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }

  void onSearchChanged(String query) => searchQuery.value = query;

  void setStatusFilter(String status) => statusFilter.value = status;

  void select(String code) => selectedCode.value = code;

  Future<void> load({bool showLoading = true}) async {
    if (showLoading) {
      isLoading.value = true;
      errorMessage.value = null;
    }
    try {
      final rows = await supabase
          .from('orders')
          .select(
            'booking_code, status, buyer_name, buyer_whatsapp, buyer_email, '
            'ticket_total, service_fee, total_amount, expires_at, paid_at, '
            'used_at, created_at, '
            'showtimes(starts_at, movies(title), studios(name, type)), '
            'order_seats(seats(row_label, seat_number))',
          )
          .order('created_at', ascending: false)
          .limit(300);

      final now = DateTime.now();
      orders.assignAll(rows.map((row) => AdminOrder.fromMap(row, now)));
    } catch (exception) {
      debugPrint('OrdersController: $exception');
      if (showLoading) {
        errorMessage.value =
            'Gagal memuat pesanan. Periksa koneksi lalu coba lagi.';
      }
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }
}
