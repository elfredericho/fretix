import 'package:flutter/foundation.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/utils/index.dart';

/// Pesanan yang masih menunggu pembayaran (fungsi get_pending_order).
Future<BookingOrder> fetchPendingOrder(String bookingCode) async {
  final response = await supabase.rpc(
    'get_pending_order',
    params: {'p_code': bookingCode},
  );
  return BookingOrder.fromMap(Map<String, dynamic>.from(response as Map));
}

/// Film asli untuk poster; kalau gagal, dibuat dari data pesanan.
Future<Movie> fetchOrderMovie(BookingOrder order) async {
  final movieId = order.movieId;
  if (movieId != null) {
    final row = await supabase
        .from('movies')
        .select()
        .eq('id', movieId)
        .maybeSingle();
    if (row != null) return Movie.fromMap(row);
  }
  return Movie(
    id: movieId ?? 0,
    title: order.movieTitle,
    genre: order.genre,
    durationMin: order.durationMin,
    ageRating: order.ageRating,
    status: 'now',
  );
}

/// Membatalkan pesanan agar kursi langsung lepas. Kalau gagal, pesanan tetap
/// kedaluwarsa sendiri dalam 15 menit.
Future<void> cancelOrder(String bookingCode) async {
  try {
    await supabase.rpc('cancel_order', params: {'p_code': bookingCode});
  } catch (exception) {
    debugPrint('cancelOrder: $exception');
  }
}

/// Dialog "Batalkan pesanan ini?" untuk halaman Checkout dan Pembayaran.
LeavePrompt cancelOrderPrompt(BookingOrder order) {
  final noun = order.seatNoun;
  return LeavePrompt(
    title: 'Batalkan pesanan ini?',
    message:
        '${capitalize(noun)} kamu sedang ditahan. Kalau keluar sekarang, '
        'pesanan ${order.bookingCode} dibatalkan dan ${noun}nya dilepas untuk pembeli lain.',
    stayLabel: 'Lanjutkan Pesanan',
    leaveLabel: 'Batalkan & Keluar',
    isDestructive: true,
    onLeave: () => cancelOrder(order.bookingCode),
  );
}
