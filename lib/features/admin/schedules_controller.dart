import 'package:flutter/foundation.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'schedule_models.dart';

class SchedulesController extends GetxController {
  final RxList<Studio> studios = RxList<Studio>([]);
  final RxList<AdminShowtime> showtimes = RxList<AdminShowtime>([]);

  /// Studio yang dipilih di tab (layar sempit).
  final RxInt selectedStudioId = RxInt(0);

  final Rx<DateTime> selectedDate = Rx<DateTime>(_today());

  /// Tanggal pertama dari tujuh tombol tanggal.
  final Rx<DateTime> windowStart = Rx<DateTime>(_today());

  final RxBool isInitializing = RxBool(true);
  final RxBool isLoadingShowtimes = RxBool(false);

  /// Gagal memuat halaman (menggantikan seluruh isi).
  final RxnString errorMessage = RxnString();

  /// Pesan di atas daftar (mis. jadwal gagal dihapus).
  final RxnString noticeMessage = RxnString();

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  List<DateTime> get visibleDates {
    final start = windowStart.value;
    return List.generate(
      7,
      (index) => DateTime(start.year, start.month, start.day + index),
    );
  }

  List<AdminShowtime> showtimesOf(int studioId) =>
      showtimes.where((showtime) => showtime.studioId == studioId).toList();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void dismissNotice() => noticeMessage.value = null;

  void selectStudio(int studioId) => selectedStudioId.value = studioId;

  void selectDate(DateTime date) {
    selectedDate.value = date;
    loadShowtimes();
  }

  /// Menggeser tujuh tombol tanggal (maju atau mundur satu minggu).
  void shiftWindow(int days) {
    final start = windowStart.value;
    final next = DateTime(start.year, start.month, start.day + days);
    windowStart.value = next;
    selectDate(next);
  }

  Future<void> load() async {
    isInitializing.value = true;
    errorMessage.value = null;
    try {
      final studioRows = await supabase
          .from('studios')
          .select('id, name, type, rows_count, cols_count, base_price')
          .order('id');
      studios.assignAll(studioRows.map(Studio.fromMap));
      if (studios.isNotEmpty) selectedStudioId.value = studios.first.id;
      await loadShowtimes();
    } catch (exception) {
      debugPrint('SchedulesController: $exception');
      errorMessage.value =
          'Gagal memuat jadwal. Periksa koneksi lalu coba lagi.';
    } finally {
      isInitializing.value = false;
    }
  }

  Future<void> loadShowtimes({bool showLoading = true}) async {
    final day = selectedDate.value;
    if (showLoading) isLoadingShowtimes.value = true;
    try {
      final from = DateTime(day.year, day.month, day.day);
      final until = DateTime(day.year, day.month, day.day + 1);

      final rows = await supabase
          .from('showtimes')
          .select(
            'id, movie_id, studio_id, starts_at, ends_at, price, '
            'movies(title, duration_min)',
          )
          .gte('starts_at', from.toUtc().toIso8601String())
          .lt('starts_at', until.toUtc().toIso8601String())
          .order('starts_at');

      final statRows = rows.isEmpty
          ? <Map<String, dynamic>>[]
          : await supabase
                .from('showtime_stats')
                .select('showtime_id, capacity, sold')
                .inFilter(
                  'showtime_id',
                  rows.map((row) => row['id'] as int).toList(),
                );
      final statsByShowtimeId = {
        for (final row in statRows) row['showtime_id'] as int: row,
      };

      // Tanggal sudah diganti selagi memuat: abaikan hasil yang usang.
      if (selectedDate.value != day) return;

      showtimes.assignAll([
        for (final row in rows)
          AdminShowtime(
            id: row['id'] as int,
            movieId: row['movie_id'] as int,
            movieTitle: (row['movies'] as Map?)?['title'] as String? ?? '-',
            durationMin:
                ((row['movies'] as Map?)?['duration_min'] as num?)?.toInt() ??
                0,
            studioId: row['studio_id'] as int,
            startsAt: DateTime.parse(row['starts_at'] as String).toLocal(),
            endsAt: DateTime.parse(row['ends_at'] as String).toLocal(),
            price: (row['price'] as num).toInt(),
            sold: (statsByShowtimeId[row['id']]?['sold'] as num?)?.toInt() ?? 0,
            capacity:
                (statsByShowtimeId[row['id']]?['capacity'] as num?)?.toInt() ??
                0,
          ),
      ]);
    } catch (exception) {
      debugPrint('SchedulesController.loadShowtimes: $exception');
      noticeMessage.value = 'Gagal memuat jadwal. Coba lagi.';
    } finally {
      if (showLoading) isLoadingShowtimes.value = false;
    }
  }

  Future<void> deleteShowtime(AdminShowtime showtime) async {
    noticeMessage.value = null;
    try {
      await supabase.rpc(
        'delete_showtime',
        params: {'p_showtime': showtime.id},
      );
      showtimes.removeWhere((existing) => existing.id == showtime.id);
    } on PostgrestException catch (exception) {
      noticeMessage.value = exception.message;
    } catch (exception) {
      debugPrint('SchedulesController.delete: $exception');
      noticeMessage.value = 'Gagal menghapus jadwal. Coba lagi.';
    }
  }
}
