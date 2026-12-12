import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';

/// Jadwal film yang belum dimulai, urut waktu, lengkap dengan data studio.
Future<List<Showtime>> fetchUpcomingShowtimes(int movieId) async {
  final rows = await supabase
      .from('showtimes')
      .select(
        'id, movie_id, starts_at, price, '
        'studios(id, name, type, rows_count, cols_count)',
      )
      .eq('movie_id', movieId)
      .gte('starts_at', DateTime.now().toUtc().toIso8601String())
      .order('starts_at');
  return rows.map(Showtime.fromMap).toList();
}

/// Mengisi jumlah kursi terjual dari view showtime_stats.
Future<List<Showtime>> attachSoldSeats(List<Showtime> showtimes) async {
  if (showtimes.isEmpty) return showtimes;
  final statRows = await supabase
      .from('showtime_stats')
      .select('showtime_id, sold')
      .inFilter(
        'showtime_id',
        showtimes.map((showtime) => showtime.id).toList(),
      );
  final soldByShowtimeId = {
    for (final row in statRows)
      row['showtime_id'] as int: (row['sold'] as num).toInt(),
  };
  return showtimes
      .map(
        (showtime) =>
            showtime.copyWith(soldSeats: soldByShowtimeId[showtime.id] ?? 0),
      )
      .toList();
}
