import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'ticket_check_model.dart';

class TicketValidationController extends GetxController {
  /// Kamera mati sendiri kalau tidak ada tiket yang terbaca selama ini.
  static const Duration cameraAutoOff = Duration(seconds: 90);

  static final RegExp _codePattern = RegExp(r'^FTX-[A-Z0-9]{5}$');

  final MobileScannerController scanner = MobileScannerController(
    autoStart: false,
    formats: const [BarcodeFormat.qrCode],
  );
  final TextEditingController codeController = TextEditingController();

  // Kamera
  final RxBool isCameraOn = RxBool(false);
  final RxBool isStartingCamera = RxBool(false);
  final RxnString cameraMessage = RxnString();
  final RxBool hasCameraError = RxBool(false);

  // Pemeriksaan
  final RxBool isChecking = RxBool(false);
  final RxBool isResetting = RxBool(false);
  final Rxn<TicketCheck> result = Rxn<TicketCheck>();

  /// Gagal memeriksa (jaringan atau database), bukan tiket tidak valid.
  final RxnString errorMessage = RxnString();

  /// Keterangan netral, mis. setelah tiket direset.
  final RxnString notice = RxnString();
  final RxnString codeError = RxnString();

  Timer? _autoOffTimer;
  String _lastCode = '';

  @override
  void onClose() {
    _autoOffTimer?.cancel();
    scanner.dispose();
    codeController.dispose();
    super.onClose();
  }

  // ── Kamera ─────────────────────────────────────────────────────────

  Future<void> toggleCamera() async {
    if (isCameraOn.value) {
      cameraMessage.value = null;
      await stopCamera();
    } else {
      await startCamera();
    }
  }

  Future<void> startCamera() async {
    if (isCameraOn.value || isStartingCamera.value) return;

    clearResult();
    cameraMessage.value = null;
    hasCameraError.value = false;
    isStartingCamera.value = true;
    // Pemindai dipasang di layar dulu, baru kamera dinyalakan.
    isCameraOn.value = true;
    try {
      await SchedulerBinding.instance.endOfFrame;
      await scanner.start();
      _autoOffTimer?.cancel();
      _autoOffTimer = Timer(cameraAutoOff, _turnOffByTimeout);
    } on MobileScannerException catch (exception) {
      isCameraOn.value = false;
      hasCameraError.value = true;
      cameraMessage.value =
          exception.errorCode == MobileScannerErrorCode.permissionDenied
          ? 'Izin kamera ditolak. Izinkan kamera di pengaturan browser, '
                'atau masukkan kode booking manual.'
          : 'Kamera tidak bisa dibuka di perangkat ini. '
                'Masukkan kode booking manual.';
    } catch (exception) {
      debugPrint('TicketValidationController.start: $exception');
      isCameraOn.value = false;
      hasCameraError.value = true;
      cameraMessage.value =
          'Kamera tidak bisa dibuka. Masukkan kode booking manual.';
    } finally {
      isStartingCamera.value = false;
    }
  }

  Future<void> stopCamera() async {
    _autoOffTimer?.cancel();
    if (!isCameraOn.value) return;
    try {
      await scanner.stop();
    } catch (exception) {
      debugPrint('TicketValidationController.stop: $exception');
    }
    isCameraOn.value = false;
  }

  void _turnOffByTimeout() {
    cameraMessage.value =
        'Kamera dimatikan otomatis karena tidak ada aktivitas.';
    hasCameraError.value = false;
    stopCamera();
  }

  // ── Pemeriksaan ────────────────────────────────────────────────────

  void onDetect(BarcodeCapture capture) {
    if (isChecking.value || !isCameraOn.value) return;
    final rawValue = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .whereType<String>()
        .where((value) => value.trim().isNotEmpty)
        .firstOrNull;
    if (rawValue == null) return;
    _handleScanned(rawValue);
  }

  Future<void> _handleScanned(String rawValue) async {
    // Dikunci sebelum await pertama supaya QR yang sama tidak diproses dua kali.
    isChecking.value = true;
    await stopCamera();

    final code = _normalizeCode(rawValue);
    if (!_codePattern.hasMatch(code)) {
      final shown = rawValue.trim();
      result.value = TicketCheck.invalid(
        bookingCode: shown.length > 40 ? '${shown.substring(0, 40)}...' : shown,
        message: 'QR ini bukan e-tiket FRETIX.',
      );
      errorMessage.value = null;
      notice.value = null;
      HapticFeedback.heavyImpact();
      isChecking.value = false;
      return;
    }
    await _check(code);
  }

  Future<void> submitManual() async {
    if (isChecking.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final code = _normalizeCode(codeController.text);
    if (!_codePattern.hasMatch(code)) {
      codeError.value = 'Format kode: FTX-XXXXX';
      return;
    }
    codeError.value = null;
    isChecking.value = true;
    await stopCamera();
    codeController.clear();
    await _check(code);
  }

  Future<void> retryCheck() async {
    if (isChecking.value || _lastCode.isEmpty) return;
    isChecking.value = true;
    await _check(_lastCode);
  }

  Future<void> _check(String code) async {
    isChecking.value = true;
    _lastCode = code;
    errorMessage.value = null;
    notice.value = null;
    result.value = null;
    try {
      final response = await supabase.rpc(
        'check_in_ticket',
        params: {'p_code': code},
      );
      final ticket = TicketCheck.fromMap(
        Map<String, dynamic>.from(response as Map),
        code: code,
      );
      result.value = ticket;
      if (ticket.status == TicketCheckStatus.valid) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.heavyImpact();
      }
    } on PostgrestException catch (exception) {
      errorMessage.value = exception.message;
    } catch (exception) {
      debugPrint('TicketValidationController.check: $exception');
      errorMessage.value =
          'Gagal memeriksa tiket. Periksa koneksi lalu coba lagi.';
    } finally {
      isChecking.value = false;
    }
  }

  /// Khusus demo: mengembalikan tiket menjadi belum digunakan.
  Future<void> resetTicket() async {
    final ticket = result.value;
    if (ticket == null || isResetting.value) return;

    isResetting.value = true;
    try {
      await supabase.rpc(
        'undo_check_in',
        params: {'p_code': ticket.bookingCode},
      );
      result.value = null;
      notice.value =
          '${ticket.bookingCode} dikembalikan menjadi belum digunakan. '
          'Tiket bisa divalidasi lagi.';
    } on PostgrestException catch (exception) {
      errorMessage.value = exception.message;
    } catch (exception) {
      debugPrint('TicketValidationController.reset: $exception');
      errorMessage.value = 'Gagal mereset tiket. Coba lagi.';
    } finally {
      isResetting.value = false;
    }
  }

  void clearResult() {
    result.value = null;
    errorMessage.value = null;
    notice.value = null;
  }

  /// 7k3q9 jadi FTX-7K3Q9, FTX7K3Q9 jadi FTX-7K3Q9.
  String _normalizeCode(String raw) {
    final code = raw.trim().toUpperCase().replaceAll(' ', '');
    if (RegExp(r'^[A-Z0-9]{5}$').hasMatch(code)) return 'FTX-$code';
    final withoutDash = RegExp(r'^FTX([A-Z0-9]{5})$').firstMatch(code);
    if (withoutDash != null) return 'FTX-${withoutDash.group(1)}';
    return code;
  }
}
