import 'package:flutter/widgets.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'schedule_models.dart';

class ScheduleFormController extends GetxController {
  ScheduleFormController({
    this.showtime,
    required this.initialDate,
    required this.studios,
    required this.defaultStudioId,
  });

  /// Kosong = tambah jadwal baru, terisi = ubah jadwal.
  final AdminShowtime? showtime;
  final DateTime initialDate;
  final List<Studio> studios;
  final int defaultStudioId;

  bool get isEditing => showtime != null;

  /// Sudah ada pesanan aktif: hanya harga yang boleh diubah.
  bool get isLocked => showtime?.isLocked ?? false;

  final RxList<MovieOption> movieOptions = RxList<MovieOption>([]);
  final RxBool isLoadingOptions = RxBool(true);

  final RxnInt movieId = RxnInt();
  final RxnInt studioId = RxnInt();
  late final Rx<DateTime> date = Rx<DateTime>(initialDate);

  /// Jam mulai, dalam menit sejak tengah malam (17:30 = 1050).
  final RxnInt startMinutes = RxnInt();

  final TextEditingController priceController = TextEditingController();

  final RxBool isSaving = RxBool(false);

  /// Pesan error per kolom: movie, studio, time, price.
  final RxMap<String, String> errors = RxMap<String, String>();
  final RxnString submitError = RxnString();

  /// Peringatan bentrok dengan jadwal lain di studio yang sama.
  final RxnString conflictMessage = RxnString();

  final RxInt _checkTrigger = RxInt(0);

  MovieOption? get selectedMovie {
    final id = movieId.value;
    return movieOptions.where((option) => option.id == id).firstOrNull;
  }

  Studio? get selectedStudio {
    final id = studioId.value;
    return studios.where((studio) => studio.id == id).firstOrNull;
  }

  DateTime? get startsAt {
    final minutes = startMinutes.value;
    final day = date.value;
    if (minutes == null) return null;
    return DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
  }

  DateTime? get endsAt {
    final start = startsAt;
    final movie = selectedMovie;
    if (start == null || movie == null) return null;
    return start.add(Duration(minutes: movie.durationMin));
  }

  String get endHelper {
    final end = endsAt;
    return end == null
        ? 'Jam selesai dihitung otomatis dari durasi film'
        : 'Selesai: ${formatJam(end)} (otomatis dari durasi film)';
  }

  @override
  void onInit() {
    super.onInit();
    final existing = showtime;
    if (existing != null) {
      movieId.value = existing.movieId;
      studioId.value = existing.studioId;
      date.value = DateTime(
        existing.startsAt.year,
        existing.startsAt.month,
        existing.startsAt.day,
      );
      startMinutes.value =
          existing.startsAt.hour * 60 + existing.startsAt.minute;
      priceController.text = '${existing.price}';
    } else {
      studioId.value = defaultStudioId;
      _applyDefaultPrice();
    }

    // Cek bentrok otomatis (tunggu 300 ms setelah isian terakhir berubah).
    debounce(
      _checkTrigger,
      (_) => _checkConflict(),
      time: const Duration(milliseconds: 300),
    );
    ever(movieId, (_) => _checkTrigger.value++);
    ever(studioId, (_) => _checkTrigger.value++);
    ever(date, (_) => _checkTrigger.value++);
    ever(startMinutes, (_) => _checkTrigger.value++);

    _loadMovieOptions();
  }

  @override
  void onClose() {
    priceController.dispose();
    super.onClose();
  }

  void clearError(String field) {
    if (errors.containsKey(field)) errors.remove(field);
  }

  void setStudio(int id) {
    studioId.value = id;
    clearError('studio');
    _applyDefaultPrice();
  }

  void _applyDefaultPrice() {
    final studio = selectedStudio;
    if (studio != null && studio.basePrice > 0) {
      priceController.text = '${studio.basePrice}';
    }
  }

  Future<void> _loadMovieOptions() async {
    try {
      final rows = await supabase
          .from('movies')
          .select('id, title, duration_min')
          .eq('status', 'now')
          .order('title');
      final options = rows.map(MovieOption.fromMap).toList();

      // Film yang sedang dijadwalkan tetap bisa dipilih walau statusnya berubah.
      final existing = showtime;
      if (existing != null &&
          !options.any((option) => option.id == existing.movieId)) {
        options.add(
          MovieOption(
            id: existing.movieId,
            title: existing.movieTitle,
            durationMin: existing.durationMin,
          ),
        );
      }
      movieOptions.assignAll(options);
      if (movieId.value == null && options.isNotEmpty) {
        movieId.value = options.first.id;
      }
    } catch (exception) {
      debugPrint('ScheduleFormController.options: $exception');
      submitError.value = 'Gagal memuat daftar film. Tutup lalu buka lagi.';
    } finally {
      isLoadingOptions.value = false;
    }
  }

  Future<void> _checkConflict() async {
    final start = startsAt;
    final end = endsAt;
    final studio = selectedStudio;
    if (start == null || end == null || studio == null) {
      conflictMessage.value = null;
      return;
    }
    try {
      final baseQuery = supabase
          .from('showtimes')
          .select('starts_at, ends_at, movies(title)')
          .eq('studio_id', studio.id)
          .lt('starts_at', end.toUtc().toIso8601String())
          .gt('ends_at', start.toUtc().toIso8601String());
      final editing = showtime;
      final rows =
          await (editing == null ? baseQuery : baseQuery.neq('id', editing.id))
              .limit(1);

      if (rows.isEmpty) {
        conflictMessage.value = null;
        return;
      }
      final other = rows.first;
      final otherStart = DateTime.parse(other['starts_at'] as String).toLocal();
      final otherEnd = DateTime.parse(other['ends_at'] as String).toLocal();
      final title =
          (other['movies'] as Map?)?['title'] as String? ?? 'jadwal lain';
      conflictMessage.value =
          'Jadwal bentrok dengan $title ${formatJam(otherStart)} - ${formatJam(otherEnd)} di ${studio.name}.';
    } catch (exception) {
      debugPrint('ScheduleFormController.conflict: $exception');
    }
  }

  bool _validate() {
    errors.clear();
    if (movieId.value == null) errors['movie'] = 'Pilih film';
    if (studioId.value == null) errors['studio'] = 'Pilih studio';
    if (startMinutes.value == null) errors['time'] = 'Pilih jam mulai';
    final price = int.tryParse(priceController.text.trim());
    if (price == null || price < 0) errors['price'] = 'Isi harga tiket';
    return errors.isEmpty;
  }

  /// true = tersimpan.
  Future<bool> save() async {
    if (isSaving.value) return false;
    FocusManager.instance.primaryFocus?.unfocus();
    submitError.value = null;
    if (!_validate()) return false;

    final conflict = conflictMessage.value;
    if (conflict != null && !isLocked) {
      submitError.value = conflict;
      return false;
    }

    isSaving.value = true;
    try {
      final price = int.parse(priceController.text.trim());
      final existing = showtime;

      if (existing != null && isLocked) {
        await supabase
            .from('showtimes')
            .update({'price': price})
            .eq('id', existing.id);
      } else {
        final payload = {
          'movie_id': movieId.value,
          'studio_id': studioId.value,
          'starts_at': startsAt!.toUtc().toIso8601String(),
          'price': price,
        };
        if (existing == null) {
          await supabase.from('showtimes').insert(payload);
        } else {
          await supabase
              .from('showtimes')
              .update(payload)
              .eq('id', existing.id);
        }
      }
      return true;
    } on PostgrestException catch (exception) {
      submitError.value = switch (exception.code) {
        '23P01' => 'Jadwal bentrok dengan jadwal lain di studio ini.',
        '42501' => 'Kamu tidak punya izin. Pastikan sudah masuk sebagai admin.',
        _ => exception.message,
      };
      return false;
    } catch (exception) {
      debugPrint('ScheduleFormController.save: $exception');
      submitError.value = 'Gagal menyimpan jadwal. Coba lagi.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
