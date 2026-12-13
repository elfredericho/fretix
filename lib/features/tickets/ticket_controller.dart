import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:fretix/core/models/index.dart';
import 'package:get/get.dart';
import 'package:universal_html/html.dart' as html;

class TicketController extends GetxController {
  TicketController({required this.bookingCode, BookingOrder? initialOrder})
    : order = Rxn<BookingOrder>(initialOrder);

  final String bookingCode;

  /// Kosong kalau halaman dibuka langsung dari alamat (tanpa data tiket).
  final Rxn<BookingOrder> order;

  final GlobalKey ticketKey = GlobalKey();
  final RxBool isDownloading = RxBool(false);
  final RxnString noticeMessage = RxnString();

  /// Menyimpan kartu tiket sebagai gambar PNG (versi web).
  Future<void> downloadTicket() async {
    if (isDownloading.value) return;
    noticeMessage.value = null;
    if (!kIsWeb) {
      noticeMessage.value = 'Unduh tiket tersedia di versi web.';
      return;
    }

    isDownloading.value = true;
    try {
      final boundary =
          ticketKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('Tiket belum siap');

      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw StateError('Gagal membuat gambar');

      final blob = html.Blob([byteData.buffer.asUint8List()], 'image/png');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..download = 'tiket-$bookingCode.png';
      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
      html.Url.revokeObjectUrl(url);
    } catch (exception) {
      debugPrint('TicketController.download: $exception');
      noticeMessage.value = 'Gagal mengunduh tiket. Coba lagi.';
    } finally {
      isDownloading.value = false;
    }
  }
}
