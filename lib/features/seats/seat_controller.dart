import 'package:flutter/foundation.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

class SeatController extends GetxController {
  SeatController({required this.showtimeId});

  final int showtimeId;

  /// Sama dengan batas di fungsi hold_seats (1 sampai 6 kursi).
  /// Reguler maksimal 6 kursi, Premium Lounge maksimal 4 kasur.
  int get maxSeats => (showtime.value?.studio.isPremium ?? false) ? 4 : 6;

  String get seatNoun => showtime.value?.studio.seatNoun ?? 'kursi';

  String get maxSeatsLabel => 'Maksimal $maxSeats $seatNoun per transaksi';

  final Rxn<Movie> movie = Rxn<Movie>();
  final Rxn<Showtime> showtime = Rxn<Showtime>();
  final RxList<Seat> seats = RxList<Seat>([]);
  final RxList<int> selectedSeatIds = RxList<int>([]);
  final RxBool isLoading = RxBool(true);
  final RxBool isSubmitting = RxBool(false);

  /// Gagal memuat halaman (menggantikan seluruh isi halaman).
  final RxnString errorMessage = RxnString();

  /// Pesan singkat di panel ringkasan (batas kursi, kursi bentrok, dan lain-lain).
  final RxnString noticeMessage = RxnString();

  int get unitPrice => showtime.value?.price ?? 0;

  int get ticketTotal => selectedSeatIds.length * unitPrice;

  bool get canContinue => selectedSeatIds.isNotEmpty && !isSubmitting.value;

  /// Kursi terpilih, urut baris lalu nomor.
  List<Seat> get selectedSeats {
    final selectedIds = selectedSeatIds.toSet();
    final result = seats.where((seat) => selectedIds.contains(seat.id)).toList()
      ..sort((first, second) {
        final byRow = first.rowLabel.compareTo(second.rowLabel);
        return byRow != 0
            ? byRow
            : first.seatNumber.compareTo(second.seatNumber);
      });
    return result;
  }

  /// Alamat halaman Pilih Jadwal (membawa tanggal dan jam yang tadi dipilih).
  String get scheduleLocation {
    final currentShowtime = showtime.value;
    if (currentShowtime == null) return '/';
    return Uri(
      path: '/jadwal/${currentShowtime.movieId}',
      queryParameters: {
        'date': formatTanggalIso(currentShowtime.startsAt),
        'showtime': '$showtimeId',
      },
    ).toString();
  }

  @override
  void onInit() {
    super.onInit();
    ever(selectedSeatIds, (_) => _syncLeaveGuard());
    load();
  }

  @override
  void onClose() {
    leaveGuard.disable(owner: this);
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final row = await supabase
          .from('showtimes')
          .select(
            'id, movie_id, starts_at, price, '
            'studios(id, name, type, rows_count, cols_count), movies(*)',
          )
          .eq('id', showtimeId)
          .maybeSingle();
      if (row == null) {
        errorMessage.value = 'Jadwal tidak ditemukan.';
        return;
      }

      final loadedShowtime = Showtime.fromMap(row);
      if (!loadedShowtime.startsAt.isAfter(DateTime.now())) {
        errorMessage.value = 'Jadwal ini sudah dimulai.';
        return;
      }
      final movieRow = row['movies'];
      if (movieRow == null) {
        errorMessage.value = 'Film tidak tersedia.';
        return;
      }

      movie.value = Movie.fromMap(Map<String, dynamic>.from(movieRow as Map));
      showtime.value = loadedShowtime;
      await _loadSeats();
    } catch (exception) {
      debugPrint('SeatController: $exception');
      errorMessage.value =
          'Gagal memuat denah kursi. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadSeats() async {
    final response = await supabase.rpc(
      'get_seat_map',
      params: {'p_showtime': showtimeId},
    );
    final rows = (response as List).cast<Map<String, dynamic>>();
    seats.assignAll(rows.map(Seat.fromMap));

    // Buang pilihan yang ternyata sudah diambil orang lain.
    selectedSeatIds.removeWhere(
      (seatId) => seats.any((seat) => seat.id == seatId && seat.isTaken),
    );
  }

  void toggleSeat(Seat seat) {
    if (seat.isTaken || isSubmitting.value) return;
    noticeMessage.value = null;

    if (selectedSeatIds.contains(seat.id)) {
      selectedSeatIds.remove(seat.id);
      return;
    }
    if (selectedSeatIds.length >= maxSeats) {
      noticeMessage.value = 'Maksimal $maxSeatsLabel kursi per transaksi.';
      return;
    }
    selectedSeatIds.add(seat.id);
  }

  void removeSeat(int seatId) {
    noticeMessage.value = null;
    selectedSeatIds.remove(seatId);
  }

  /// Menahan kursi 15 menit. Mengembalikan kode booking kalau berhasil.
  Future<String?> holdSeats() async {
    if (!canContinue) return null;
    isSubmitting.value = true;
    noticeMessage.value = null;
    try {
      final response = await supabase.rpc(
        'hold_seats',
        params: {
          'p_showtime': showtimeId,
          'p_seat_ids': selectedSeatIds.toList(),
        },
      );
      final ticket = Map<String, dynamic>.from(response as Map);
      return ticket['booking_code'] as String;
    } on PostgrestException catch (exception) {
      // Pesan dari fungsi sudah berbahasa Indonesia, mis. "Kursi sudah dipesan
      // orang lain".
      noticeMessage.value = exception.message;
      await _refreshSeatsQuietly();
      return null;
    } catch (exception) {
      debugPrint('SeatController.holdSeats: $exception');
      noticeMessage.value = 'Gagal memesan kursi. Coba lagi.';
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> _refreshSeatsQuietly() async {
    try {
      await _loadSeats();
    } catch (exception) {
      debugPrint('SeatController.refresh: $exception');
    }
  }

  /// Dialog keluar aktif selama ada kursi yang dipilih.
  void _syncLeaveGuard() {
    if (selectedSeatIds.isEmpty) {
      leaveGuard.disable(owner: this);
      return;
    }
    leaveGuard.enable(
      const LeavePrompt(
        title: 'Tinggalkan pemilihan kursi?',
        message: 'Kursi yang kamu pilih belum dipesan dan akan hilang kalau kamu keluar sekarang.',
        stayLabel: 'Lanjut Pilih Kursi',
      ),
      owner: this,
    );
  }
}
