import 'dart:async';


import 'package:flutter/widgets.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentMethodOption {
  const PaymentMethodOption({
    required this.id,
    required this.title,
    required this.description,
  });

  final String id;
  final String title;
  final String description;
}

class CheckoutController extends GetxController {
  CheckoutController({required this.bookingCode});

  final String bookingCode;

  static const paymentMethods = [
    PaymentMethodOption(
      id: 'bank',
      title: 'Transfer Bank',
      description: 'Transfer manual ke rekening FRETIX',
    ),
    PaymentMethodOption(id: 'qris', title: 'QRIS', description: 'Scan kode QR'),
  ];

  final Rxn<BookingOrder> order = Rxn<BookingOrder>();
  final Rxn<Movie> movie = Rxn<Movie>();
  final RxBool isLoading = RxBool(true);
  final RxBool isSubmitting = RxBool(false);
  final RxBool isExpired = RxBool(false);
  final RxInt remainingSeconds = RxInt(0);
  final RxString paymentMethod = RxString('bank');

  /// Gagal memuat pesanan (menggantikan seluruh isi halaman).
  final RxnString errorMessage = RxnString();

  /// Gagal menyimpan data pemesan.
  final RxnString submitError = RxnString();

  final RxnString nameError = RxnString();
  final RxnString whatsappError = RxnString();
  final RxnString emailError = RxnString();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController whatsappController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  Timer? _countdownTimer;
  DateTime _expiresAt = DateTime.now();

  bool get canSubmit => !isSubmitting.value && !isExpired.value;

  bool get isTimeRunningOut => remainingSeconds.value <= 60 && !isExpired.value;

  /// 13:12
  String get remainingLabel {
    final seconds = remainingSeconds.value;
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final restSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$restSeconds';
  }

  /// Kembali ke Pilih Kursi (kursi sudah dilepas lewat dialog keluar).
  String get seatSelectionLocation {
    final showtimeId = order.value?.showtimeId;
    return showtimeId == null ? '/' : '/kursi/$showtimeId';
  }

  String get paymentLocation => Uri(
    path: '/pembayaran/$bookingCode',
    queryParameters: {'method': paymentMethod.value},
  ).toString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    leaveGuard.disable(owner: this);
    nameController.dispose();
    whatsappController.dispose();
    emailController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final response = await supabase.rpc(
        'get_pending_order',
        params: {'p_code': bookingCode},
      );
      final loadedOrder = BookingOrder.fromMap(
        Map<String, dynamic>.from(response as Map),
      );
      movie.value = await _loadMovie(loadedOrder);
      order.value = loadedOrder;
      _startCountdown(loadedOrder.expiresAt);
      _enableLeaveGuard(loadedOrder);
    } on PostgrestException catch (exception) {
      errorMessage.value = exception.message;
    } catch (exception) {
      debugPrint('CheckoutController: $exception');
      errorMessage.value =
          'Gagal memuat pesanan. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Film asli (untuk poster); kalau gagal, pakai data dari pesanan.
  Future<Movie> _loadMovie(BookingOrder loadedOrder) async {
    final movieId = loadedOrder.movieId;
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
      title: loadedOrder.movieTitle,
      genre: loadedOrder.genre,
      durationMin: loadedOrder.durationMin,
      ageRating: loadedOrder.ageRating,
      status: 'now',
    );
  }

  void _startCountdown(DateTime expiresAt) {
    _expiresAt = expiresAt;
    _countdownTimer?.cancel();
    _tick();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _tick(),
    );
  }

  void _tick() {
    final secondsLeft = _expiresAt.difference(DateTime.now()).inSeconds;
    if (secondsLeft <= 0) {
      remainingSeconds.value = 0;
      isExpired.value = true;
      _countdownTimer?.cancel();
      // Pesanan sudah kedaluwarsa, tidak ada lagi yang perlu dibatalkan.
      leaveGuard.disable(owner: this);
      return;
    }
    remainingSeconds.value = secondsLeft;
  }

  void selectPaymentMethod(String methodId) => paymentMethod.value = methodId;

  /// Menyimpan data pemesan. true = berhasil, lanjut ke Pembayaran.
  Future<bool> submit() async {
    if (!canSubmit || !_validate()) return false;

    isSubmitting.value = true;
    submitError.value = null;
    try {
      await supabase.rpc(
        'set_buyer',
        params: {
          'p_code': bookingCode,
          'p_name': nameController.text.trim(),
          'p_whatsapp': '+62${_whatsappDigits()}',
          'p_email': emailController.text.trim(),
        },
      );
      return true;
    } on PostgrestException catch (exception) {
      submitError.value = exception.message;
      return false;
    } catch (exception) {
      debugPrint('CheckoutController.submit: $exception');
      submitError.value = 'Gagal menyimpan data. Coba lagi.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// 0812-3456-7890, 62812..., atau 812... semuanya jadi 8123456789...
  String _whatsappDigits() {
    var digits = whatsappController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('62')) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }

  bool _validate() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();

    nameError.value = name.length < 2 ? 'Nama wajib diisi' : null;
    whatsappError.value = RegExp(r'^8[0-9]{8,12}$').hasMatch(_whatsappDigits())
        ? null
        : 'Nomor WhatsApp tidak valid';
    emailError.value =
        email.isEmpty || RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : 'Format email tidak valid';

    return nameError.value == null &&
        whatsappError.value == null &&
        emailError.value == null;
  }

  /// Keluar dari Checkout = pesanan dibatalkan, kursi dilepas.
  void _enableLeaveGuard(BookingOrder loadedOrder) {
    final noun = loadedOrder.seatNoun;
    leaveGuard.enable(
      LeavePrompt(
        title: 'Batalkan pesanan ini?',
        message:
            '${capitalize(noun)} kamu sedang ditahan. Kalau keluar sekarang, '
            'pesanan $bookingCode dibatalkan dan ${noun}nya dilepas untuk pembeli lain.',
        stayLabel: 'Lanjutkan Pesanan',
        leaveLabel: 'Batalkan & Keluar',
        isDestructive: true,
        onLeave: _cancelOrder,
      ),
      owner: this,
    );
  }

  Future<void> _cancelOrder() async {
    try {
      await supabase.rpc('cancel_order', params: {'p_code': bookingCode});
    } catch (exception) {
      // Kalau gagal, pesanan tetap kedaluwarsa sendiri dalam 15 menit.
      debugPrint('CheckoutController.cancel: $exception');
    }
  }
}
