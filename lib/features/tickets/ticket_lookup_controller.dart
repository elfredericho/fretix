import 'package:flutter/widgets.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

class TicketLookupController extends GetxController {
  final TextEditingController codeController = TextEditingController();
  final TextEditingController last4Controller = TextEditingController();

  final RxBool isSearching = RxBool(false);

  /// Hasil pencarian (kosong kalau belum mencari atau gagal).
  final Rxn<BookingOrder> result = Rxn<BookingOrder>();

  /// Kotak peringatan merah di bawah form.
  final RxnString alertTitle = RxnString();
  final RxnString alertMessage = RxnString();

  /// Error per kolom.
  final RxnString codeError = RxnString();
  final RxnString last4Error = RxnString();

  @override
  void onClose() {
    codeController.dispose();
    last4Controller.dispose();
    super.onClose();
  }

  /// "7k3q9" jadi "FTX-7K3Q9" (awalan ditambahkan otomatis).
  String _normalizedCode() {
    final code = codeController.text.trim().toUpperCase().replaceAll(' ', '');
    return RegExp(r'^[A-Z0-9]{5}$').hasMatch(code) ? 'FTX-$code' : code;
  }

  bool _validate() {
    codeError.value = _normalizedCode().isEmpty
        ? 'Kode booking wajib diisi'
        : null;
    last4Error.value =
        RegExp(r'^[0-9]{4}$').hasMatch(last4Controller.text.trim())
        ? null
        : 'Masukkan 4 digit terakhir nomor WhatsApp';
    return codeError.value == null && last4Error.value == null;
  }

  void _showAlert(String title, String message) {
    alertTitle.value = title;
    alertMessage.value = message;
  }

  Future<void> search() async {
    if (isSearching.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_validate()) return;

    isSearching.value = true;
    result.value = null;
    alertTitle.value = null;
    alertMessage.value = null;
    try {
      final response = await supabase.rpc(
        'lookup_ticket',
        params: {
          'p_code': _normalizedCode(),
          'p_last4': last4Controller.text.trim(),
        },
      );
      final data = Map<String, dynamic>.from(response as Map);

      if (data['ok'] == true) {
        result.value = BookingOrder.fromMap(
          Map<String, dynamic>.from(data['ticket'] as Map),
        );
      } else if (data['error'] == 'locked') {
        _showAlert(
          'Terlalu banyak percobaan',
          'Kode ini dikunci sementara. Coba lagi dalam 10 menit.',
        );
      } else {
        _showAlert(
          'Kode booking atau nomor tidak cocok',
          'Periksa kembali kode booking dan 4 digit terakhir nomor WhatsApp yang kamu isi saat checkout.',
        );
      }
    } on PostgrestException catch (exception) {
      _showAlert('Gagal mencari tiket', exception.message);
    } catch (exception) {
      debugPrint('TicketLookupController: $exception');
      _showAlert('Gagal mencari tiket', 'Periksa koneksi lalu coba lagi.');
    } finally {
      isSearching.value = false;
    }
  }
}
