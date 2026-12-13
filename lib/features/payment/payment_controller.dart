import 'package:flutter/foundation.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/order_queries.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

abstract final class PaymentConfig {
  /// Taruh gambar QRIS di sini (ganti ke .jpg kalau formatnya jpg).
  static const qrisAssetPath = 'assets/images/qris.gif';

  static const bankName = 'Bank Contoh';
  static const accountNumber = '1234567890';
  static const accountHolder = 'FRETIX Cinema';
}

enum PaymentMethod { bank, qris }

class PaymentController extends GetxController {
  PaymentController({required this.bookingCode, required this.method});

  final String bookingCode;
  final PaymentMethod method;

  final Rxn<BookingOrder> order = Rxn<BookingOrder>();
  final Rxn<Movie> movie = Rxn<Movie>();
  final RxBool isLoading = RxBool(true);
  final RxBool isPaying = RxBool(false);

  /// Gagal memuat pesanan (menggantikan seluruh isi halaman).
  final RxnString errorMessage = RxnString();

  /// Pesan singkat dari aksi bayar.
  final RxnString noticeMessage = RxnString();

  final OrderCountdown countdown = OrderCountdown();

  bool get canPay => !isPaying.value && !countdown.isExpired.value;

  String get checkoutLocation => '/checkout/$bookingCode';

  String get seatSelectionLocation {
    final showtimeId = order.value?.showtimeId;
    return showtimeId == null ? '/' : '/kursi/$showtimeId';
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    countdown.dispose();
    leaveGuard.disable(owner: this);
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final loadedOrder = await fetchPendingOrder(bookingCode);
      movie.value = await fetchOrderMovie(loadedOrder);
      order.value = loadedOrder;

      countdown.start(
        loadedOrder.expiresAt,
        onExpired: () => leaveGuard.disable(owner: this),
      );
      if (!countdown.isExpired.value) {
        leaveGuard.enable(cancelOrderPrompt(loadedOrder), owner: this);
      }
    } on PostgrestException catch (exception) {
      errorMessage.value = exception.message;
    } catch (exception) {
      debugPrint('PaymentController: $exception');
      errorMessage.value =
          'Gagal memuat pesanan. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  /// "Saya Sudah Bayar": pesanan jadi Lunas. Mengembalikan data tiket.
  Future<BookingOrder?> payOrder() async {
    if (!canPay) return null;
    isPaying.value = true;
    noticeMessage.value = null;
    try {
      final response = await supabase.rpc(
        'pay_order',
        params: {'p_code': bookingCode},
      );
      final paidOrder = BookingOrder.fromMap(
        Map<String, dynamic>.from(response as Map),
      );
      // Sudah lunas: tidak ada lagi yang perlu dibatalkan.
      countdown.dispose();
      leaveGuard.disable(owner: this);
      return paidOrder;
    } on PostgrestException catch (exception) {
      noticeMessage.value = exception.message;
      return null;
    } catch (exception) {
      debugPrint('PaymentController.payOrder: $exception');
      noticeMessage.value = 'Gagal memproses pembayaran. Coba lagi.';
      return null;
    } finally {
      isPaying.value = false;
    }
  }
}
