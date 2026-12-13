import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'ticket_controller.dart';

class TicketPage extends StatelessWidget {
  const TicketPage({super.key, required this.bookingCode, this.initialOrder});

  final String bookingCode;
  final BookingOrder? initialOrder;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TicketController>(
      init: TicketController(
        bookingCode: bookingCode,
        initialOrder: initialOrder,
      ),
      tag: 'ticket_$bookingCode',
      builder: (controller) => Obx(() {
        final order = controller.order.value;

        if (order == null) {
          return _Unavailable(
            title: 'Data tiket tidak tersedia',
            message: 'Buka tiketmu lewat Cek Tiket dengan kode booking dan 4 digit terakhir nomor WhatsApp.',
            primaryLabel: 'Buka Cek Tiket',
            onPrimary: () => context.go('/cek-tiket'),
          );
        }
        if (!order.isPaid) {
          final isPending = order.status == 'pending';
          return _Unavailable(
            title: isPending ? 'Pesanan belum dibayar' : 'Tiket tidak aktif',
            message: isPending
                ? 'E-tiket muncul setelah pembayaran selesai.'
                : 'Pesanan ini sudah ${order.status == 'expired' ? 'kedaluwarsa' : 'dibatalkan'}.',
            primaryLabel: isPending ? 'Lanjutkan Pembayaran' : 'Buka Cek Tiket',
            onPrimary: () => context.go(
              isPending ? '/checkout/${order.bookingCode}' : '/cek-tiket',
            ),
          );
        }
        return Breakpoints.isTwoColumn(context)
            ? _TwoColumnLayout(controller: controller, order: order)
            : _SingleColumnLayout(controller: controller, order: order);
      }),
    );
  }
}

// ── Tata letak ───────────────────────────────────────────────────────

class _SingleColumnLayout extends StatelessWidget {
  const _SingleColumnLayout({required this.controller, required this.order});

  final TicketController controller;
  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PageTitleBar(title: 'E-Tiket', onBack: () => context.go('/')),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TicketCapture(
                      controller: controller,
                      order: order,
                      isLarge: false,
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _Actions(controller: controller, isRow: false),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TwoColumnLayout extends StatelessWidget {
  const _TwoColumnLayout({required this.controller, required this.order});

  final TicketController controller;
  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              _SuccessHeader(order: order),
              const SizedBox(height: 32),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 32,
                runSpacing: 24,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  SizedBox(
                    width: 504,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TicketCapture(
                          controller: controller,
                          order: order,
                          isLarge: true,
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: _Actions(controller: controller, isRow: true),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 340, child: _GuideCard(order: order)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu tiket yang dibungkus RepaintBoundary supaya bisa diunduh sebagai gambar.
class _TicketCapture extends StatelessWidget {
  const _TicketCapture({
    required this.controller,
    required this.order,
    required this.isLarge,
  });

  final TicketController controller;
  final BookingOrder order;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return RepaintBoundary(
      key: controller.ticketKey,
      child: Container(
        color: fColors.background,
        padding: const EdgeInsets.all(12),
        child: TicketCard(order: order, isLarge: isLarge),
      ),
    );
  }
}

// ── Aksi ─────────────────────────────────────────────────────────────

class _Actions extends StatelessWidget {
  const _Actions({required this.controller, required this.isRow});

  final TicketController controller;
  final bool isRow;

  @override
  Widget build(BuildContext context) {
    final downloadButton = Obx(() {
      final isDownloading = controller.isDownloading.value;
      return _ActionButton(
        label: isDownloading ? 'Menyiapkan...' : 'Unduh Tiket',
        icon: FLucideIcons.download,
        isFilled: true,
        onTap: isDownloading ? null : controller.downloadTicket,
      );
    });
    final homeButton = _ActionButton(
      label: 'Kembali ke Beranda',
      isFilled: false,
      onTap: () => context.go('/'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Obx(() {
          final noticeMessage = controller.noticeMessage.value;
          return noticeMessage == null
              ? const SizedBox.shrink()
              : NoticeText(noticeMessage);
        }),
        if (isRow)
          Row(
            children: [
              Expanded(child: downloadButton),
              const SizedBox(width: 12),
              Expanded(child: homeButton),
            ],
          )
        else ...[
          downloadButton,
          const SizedBox(height: 12),
          homeButton,
        ],
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.isFilled,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isFilled;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final contentColor = isFilled ? fColors.primaryForeground : fColors.primary;

    return SizedBox(
      height: 48,
      child: Material(
        color: isFilled ? fColors.primary : fColors.background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isFilled ? BorderSide.none : BorderSide(color: fColors.primary),
        ),
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: contentColor),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                    color: contentColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Layar lebar: header dan panduan ──────────────────────────────────

class _SuccessHeader extends StatelessWidget {
  const _SuccessHeader({required this.order});

  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;
    final dotColor = order.isUsed
        ? fColors.mutedForeground
        : fCustomColors.success;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: fColors.secondary,
            border: Border.all(color: fColors.border),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                order.isUsed ? 'Tiket Sudah Digunakan' : 'Pembayaran Berhasil',
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('E-Tiket Anda', style: fTypography.display.lg),
        const SizedBox(height: 4),
        Text(
          'Simpan atau unduh e-tiket ini untuk masuk ke dalam studio bioskop.',
          textAlign: TextAlign.center,
          style: fTypography.body.xs.copyWith(color: fColors.mutedForeground),
        ),
      ],
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.order});

  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const _GuideIcon(icon: Icons.info_outline),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Panduan Masuk Studio',
                  style: fTypography.display.lg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _GuideStep(
            icon: Icons.schedule,
            title: 'Datang 15 menit lebih awal',
            description:
                'Pintu studio dibuka 15 menit sebelum jadwal tayang dimulai.',
          ),
          const SizedBox(height: 20),
          const _GuideStep(
            icon: Icons.qr_code_scanner,
            title: 'Tunjukkan QR Code',
            description: 'Siapkan QR code di layar ponsel atau hasil unduhan untuk dipindai petugas di pintu studio.',
          ),
          const SizedBox(height: 20),
          _GuideStep(
            icon: Icons.confirmation_number_outlined,
            title: 'Kode Booking: ${order.bookingCode}',
            description: 'Gunakan kode booking ini untuk bantuan di meja layanan bioskop.',
          ),
        ],
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GuideIcon(icon: icon),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: fTypography.display.sm),
              const SizedBox(height: 4),
              Text(
                description,
                style: fTypography.body.xs2.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GuideIcon extends StatelessWidget {
  const _GuideIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: fColors.primary),
    );
  }
}

// ── Tiket tidak tersedia ─────────────────────────────────────────────

class _Unavailable extends StatelessWidget {
  const _Unavailable({
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: fTypography.display.lg,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: fTypography.body.xs.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 20),
              _ActionButton(
                label: primaryLabel,
                isFilled: true,
                onTap: onPrimary,
              ),
              const SizedBox(height: 12),
              _ActionButton(
                label: 'Kembali ke Beranda',
                isFilled: false,
                onTap: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
