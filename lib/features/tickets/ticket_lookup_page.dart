import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'ticket_lookup_controller.dart';

class TicketLookupPage extends StatelessWidget {
  const TicketLookupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isTwoColumn = Breakpoints.isTwoColumn(context);

    return GetBuilder<TicketLookupController>(
      init: TicketLookupController(),
      builder: (controller) => Column(
        children: [
          if (!isTwoColumn)
            PageTitleBar(title: 'Cek Tiket', onBack: () => context.go('/')),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isTwoColumn ? 32 : 16,
                isTwoColumn ? 32 : 12,
                isTwoColumn ? 32 : 16,
                32,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Heading(),
                      const SizedBox(height: 20),
                      _LookupForm(controller: controller),
                      const SizedBox(height: 24),
                      Container(height: 1, color: context.fColors.border),
                      const SizedBox(height: 24),
                      _LookupResult(controller: controller),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cek Tiket Kamu',
          style: fTypography.display.lg.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Masukkan kode booking dan 4 digit terakhir nomor WhatsApp yang kamu isi saat checkout.',
          style: fTypography.body.xs2.copyWith(
            fontSize: 13,
            color: fColors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

// ── Form ─────────────────────────────────────────────────────────────

class _LookupForm extends StatelessWidget {
  const _LookupForm({required this.controller});

  final TicketLookupController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final codeStyle = fTypography.body.sm.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
    );

    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledTextField(
            label: 'Kode Booking',
            hintText: 'FTX-XXXXX',
            textController: controller.codeController,
            errorText: controller.codeError.value,
            textStyle: codeStyle,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-]')),
              TextInputFormatter.withFunction(
                (oldValue, newValue) =>
                    newValue.copyWith(text: newValue.text.toUpperCase()),
              ),
            ],
            prefix: Padding(
              padding: const EdgeInsets.only(left: 14, right: 8),
              child: Icon(
                FLucideIcons.ticket,
                size: 18,
                color: fColors.mutedForeground,
              ),
            ),
            onChanged: (_) => controller.codeError.value = null,
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            label: '4 digit terakhir WhatsApp',
            hintText: '0000',
            helperText: 'Nomor yang kamu isi saat checkout.',
            textController: controller.last4Controller,
            errorText: controller.last4Error.value,
            textStyle: codeStyle,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            maxLength: 4,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => controller.last4Error.value = null,
            onSubmitted: (_) => controller.search(),
          ),
          const SizedBox(height: 20),
          _SearchButton(controller: controller),
        ],
      ),
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.controller});

  final TicketLookupController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final isSearching = controller.isSearching.value;
      return SizedBox(
        height: 48,
        child: Material(
          color: isSearching ? fColors.muted : fColors.primary,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isSearching ? null : controller.search,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    FLucideIcons.search,
                    size: 18,
                    color: isSearching
                        ? fColors.mutedForeground
                        : fColors.primaryForeground,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isSearching ? 'Mencari...' : 'Cari Tiket',
                    style: fTypography.body.xs.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSearching
                          ? fColors.mutedForeground
                          : fColors.primaryForeground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

// ── Hasil ────────────────────────────────────────────────────────────

/// Salah satu dari: memuat, tiket ditemukan, peringatan, atau belum mencari.
class _LookupResult extends StatelessWidget {
  const _LookupResult({required this.controller});

  final TicketLookupController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSearching = controller.isSearching.value;
      final result = controller.result.value;
      final alertTitle = controller.alertTitle.value;
      final alertMessage = controller.alertMessage.value;

      if (isSearching) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: FCircularProgress()),
        );
      }
      if (result != null) return _ResultCard(order: result);
      if (alertTitle != null) {
        return _ErrorAlert(title: alertTitle, message: alertMessage ?? '');
      }
      return const _EmptyState();
    });
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.order});

  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(16),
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
              Text(
                'Kode:',
                style: fTypography.body.xs2.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order.bookingCode,
                  style: fTypography.display.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              OrderStatusBadge(order),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: fColors.border),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 80,
                height: 112,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PosterArt(order.toMovie()),
                      Positioned(
                        top: 6,
                        left: 6,
                        child: AgeBadge(order.ageRating),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.movieTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: fTypography.display.sm.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.studioName} · ${order.studioTypeLabel}',
                      style: fTypography.body.xs2.copyWith(
                        color: fColors.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DetailLine(
                      icon: Icons.calendar_today_outlined,
                      text:
                          '${tanggalSingkat(order.startsAt)} · ${formatJam(order.startsAt)}',
                    ),
                    if (order.seatLabels.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _DetailLine(
                        icon: Icons.event_seat_outlined,
                        text:
                            '${capitalize(order.seatNoun)}: ${order.seatLabels.join(', ')}',
                        isEmphasized: true,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: fColors.border),
          const SizedBox(height: 12),
          _ResultAction(order: order),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.text,
    this.isEmphasized = false,
  });

  final IconData icon;
  final String text;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Row(
      children: [
        Icon(icon, size: 16, color: fColors.mutedForeground),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: fTypography.body.xs2.copyWith(
              fontWeight: isEmphasized ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

/// Lunas: lihat e-tiket. Menunggu: lanjut bayar. Lainnya: hanya keterangan.
class _ResultAction extends StatelessWidget {
  const _ResultAction({required this.order});

  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    String? label;
    VoidCallback? onTap;
    if (order.isPaid) {
      label = 'Lihat E-Tiket';
      onTap = () => context.go('/tiket/${order.bookingCode}', extra: order);
    } else if (order.status == 'pending') {
      label = 'Lanjutkan Pembayaran';
      onTap = () => context.go('/checkout/${order.bookingCode}');
    }

    if (label == null) {
      return Text(
        order.status == 'expired'
            ? 'Pesanan ini sudah kedaluwarsa.'
            : 'Pesanan ini dibatalkan.',
        style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
      );
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: fTypography.body.xs.copyWith(
                fontWeight: FontWeight.w600,
                color: fColors.primary,
              ),
            ),
          ),
          Icon(FLucideIcons.arrowRight, size: 18, color: fColors.primary),
        ],
      ),
    );
  }
}

class _ErrorAlert extends StatelessWidget {
  const _ErrorAlert({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: fColors.destructive.withValues(alpha: 0.06),
          border: Border.all(color: fColors.destructive),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              FLucideIcons.circleAlert,
              size: 20,
              color: fColors.destructive,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: fTypography.body.xs.copyWith(
                      fontWeight: FontWeight.w600,
                      color: fColors.destructive,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(message, style: fTypography.body.xs2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: fColors.secondary.withValues(alpha: 0.6),
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: fColors.muted,
              shape: BoxShape.circle,
            ),
            child: Icon(
              FLucideIcons.ticket,
              size: 22,
              color: fColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 10),
          Text('Belum ada tiket dicari', style: fTypography.display.sm),
          const SizedBox(height: 4),
          Text(
            'Masukkan kode booking dan 4 digit terakhir nomor WhatsApp-mu untuk melihat e-tiket.',
            textAlign: TextAlign.center,
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
