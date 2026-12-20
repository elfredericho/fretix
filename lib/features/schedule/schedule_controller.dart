import 'package:flutter/foundation.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/showtime_queries.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';

/// Jadwal satu studio pada satu tanggal.
class StudioSchedule {
  const StudioSchedule({required this.studio, required this.showtimes});

  final Studio studio;
  final List<Showtime> showtimes;
}

class ScheduleController extends GetxController {
  ScheduleController({
    required this.movieId,
    this.initialDate,
    this.initialShowtimeId,
  });

  final int movieId;
  final DateTime? initialDate;
  final int? initialShowtimeId;

  final Rxn<Movie> movie = Rxn<Movie>();
  final RxList<Showtime> allShowtimes = RxList<Showtime>([]);
  final RxBool isLoading = RxBool(true);
  final RxnString errorMessage = RxnString();
  final RxInt selectedDateIndex = RxInt(0);
  final RxnInt selectedShowtimeId = RxnInt();

  /// 7 hari ke depan, mulai hari ini.
  final List<DateTime> availableDates = () {
    final currentTime = DateTime.now();
    final today = DateTime(
      currentTime.year,
      currentTime.month,
      currentTime.day,
    );
    return List.generate(7, (i) => today.add(Duration(days: i)));
  }();

  DateTime get selectedDate => availableDates[selectedDateIndex.value];

  List<StudioSchedule> get studioSchedules {
    final date = selectedDate;
    final showtimesByStudioId = <int, List<Showtime>>{};
    for (final showtime in allShowtimes) {
      if (!isSameDay(showtime.startsAt, date)) continue;
      showtimesByStudioId
          .putIfAbsent(showtime.studio.id, () => [])
          .add(showtime);
    }

    final schedules = [
      for (final studioShowtimes in showtimesByStudioId.values)
        StudioSchedule(
          studio: studioShowtimes.first.studio,
          showtimes: studioShowtimes
            ..sort(
              (first, second) => first.startsAt.compareTo(second.startsAt),
            ),
        ),
    ];
    schedules.sort((first, second) {
      final byTime = first.showtimes.first.startsAt.compareTo(
        second.showtimes.first.startsAt,
      );
      return byTime != 0 ? byTime : first.studio.id.compareTo(second.studio.id);
    });
    return schedules;
  }

  Showtime? get selectedShowtime {
    final showtimeId = selectedShowtimeId.value;
    if (showtimeId == null) return null;
    return allShowtimes
        .where((showtime) => showtime.id == showtimeId)
        .firstOrNull;
  }

  /// "Sab, 12 Des · 17:30 · Studio 1" (null kalau belum ada yang dipilih).
  String? get selectionSummary {
    final showtime = selectedShowtime;
    if (showtime == null) return null;
    return '${tanggalSingkat(showtime.startsAt)} · '
        '${formatJam(showtime.startsAt)} · ${showtime.studio.name}';
  }

  @override
  void onInit() {
    super.onInit();
    ever(selectedShowtimeId, (_) => _syncLeaveGuard());
    load();
  }

  @override
  void onClose() {
    leaveGuard.disable(owner: this);
    super.onClose();
  }

  void selectDate(int index) {
    selectedDateIndex.value = index;
    // Jam yang dipilih di tanggal lain dibatalkan.
    final showtime = selectedShowtime;
    if (showtime != null && !isSameDay(showtime.startsAt, selectedDate)) {
      selectedShowtimeId.value = null;
    }
  }

  void selectShowtime(Showtime showtime) {
    if (showtime.isSoldOut) return;
    selectedShowtimeId.value = showtime.id;
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final movieRow = await supabase
          .from('movies')
          .select()
          .eq('id', movieId)
          .maybeSingle();
      if (movieRow == null) {
        errorMessage.value = 'Film tidak ditemukan.';
        return;
      }
      movie.value = Movie.fromMap(movieRow);

      final showtimes = await fetchUpcomingShowtimes(movieId);
      allShowtimes.assignAll(await attachSoldSeats(showtimes));
      _applyInitialSelection();
    } catch (exception) {
      debugPrint('ScheduleController: $exception');
      errorMessage.value =
          'Gagal memuat jadwal. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Memakai tanggal dan jam dari alamat halaman (kalau ada).
  void _applyInitialSelection() {
    final preselected = allShowtimes
        .where((showtime) => showtime.id == initialShowtimeId)
        .firstOrNull;
    final targetDate = preselected?.startsAt ?? initialDate;
    if (targetDate != null) {
      final index = availableDates.indexWhere(
        (date) => isSameDay(date, targetDate),
      );
      if (index >= 0) selectedDateIndex.value = index;
    }
    if (preselected != null && !preselected.isSoldOut) {
      selectedShowtimeId.value = preselected.id;
    }
  }

  /// Dialog keluar aktif setelah pengguna memilih jam tayang.
  void _syncLeaveGuard() {
    if (selectedShowtimeId.value == null) {
      leaveGuard.disable(owner: this);
      return;
    }
    leaveGuard.enable(
      const LeavePrompt(
        title: 'Keluar dari pemilihan jadwal?',
        message: 'Jam tayang yang kamu pilih belum disimpan. Kamu bisa memilihnya lagi kapan saja.',
      ),
      owner: this,
    );
  }
}
