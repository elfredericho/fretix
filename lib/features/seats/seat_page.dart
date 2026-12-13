import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'seat_controller.dart';

String _studioTypeLabel(Studio studio) =>
    studio.isPremium ? 'Premium Lounge' : 'Reguler';

class SeatPage extends StatelessWidget {
  const SeatPage({super.key, required this.showtimeId});

  final int showtimeId;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SeatController>(
      init: SeatController(showtimeId: showtimeId),
      tag: 'seat_$showtimeId',
      builder: (controller) => Obx(() {
        final errorMessage = controller.errorMessage.value;
        final isLoading = controller.isLoading.value;
        final movie = controller.movie.value;
        final showtime = controller.showtime.value;

        if (errorMessage != null) {
          return ErrorState(
            message: errorMessage,
            onRetry: controller.load,
            secondaryLabel: 'Kembali ke Beranda',
            onSecondary: () => context.go('/'),
          );
        }
        if (isLoading || movie == null || showtime == null) {
          return const Center(child: FCircularProgress());
        }
        return Breakpoints.isTwoColumn(context)
            ? _TwoColumnLayout(
                controller: controller,
                movie: movie,
                showtime: showtime,
              )
            : _SingleColumnLayout(
                controller: controller,
                movie: movie,
                showtime: showtime,
              );
      }),
    );
  }
}

// ── Tata letak ───────────────────────────────────────────────────────

class _SingleColumnLayout extends StatelessWidget {
  const _SingleColumnLayout({
    required this.controller,
    required this.movie,
    required this.showtime,
  });

  final SeatController controller;
  final Movie movie;
  final Showtime showtime;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PageTitleBar(
          title: 'Pilih Kursi',
          onBack: () => context.go(controller.scheduleLocation),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SessionInfo(movie: movie, showtime: showtime),
                const SizedBox(height: 20),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: ScreenArc(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: _MaxSeatsCapsule(label: controller.maxSeatsLabel),
                ),
                const SizedBox(height: 16),
                const SeatLegend(),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: _SeatMapView(
                    controller: controller,
                    studio: showtime.studio,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        _BottomBar(controller: controller),
      ],
    );
  }
}

class _TwoColumnLayout extends StatelessWidget {
  const _TwoColumnLayout({
    required this.controller,
    required this.movie,
    required this.showtime,
  });

  final SeatController controller;
  final Movie movie;
  final Showtime showtime;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final studio = showtime.studio;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => navigateWithLeaveGuard(
                  context,
                  () => context.go(controller.scheduleLocation),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      FLucideIcons.arrowLeft,
                      size: 16,
                      color: fColors.mutedForeground,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Kembali',
                      style: fTypography.body.xs2.copyWith(
                        color: fColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text('Pilih Kursi', style: fTypography.display.lg),
              const SizedBox(height: 4),
              Text(
                '${movie.title} · ${studio.name} (${_studioTypeLabel(studio)}) · '
                '${tanggalSingkat(showtime.startsAt)} · ${formatJam(showtime.startsAt)}',
                style: fTypography.body.xs.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (studio.isPremium) ...[
                              _PremiumStrip(studio: studio),
                              const SizedBox(height: 12),
                            ],
                            _SeatPanel(controller: controller, studio: studio),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(
                      width: 340,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _OrderSummaryCard(
                          controller: controller,
                          movie: movie,
                          showtime: showtime,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Bagian atas dan denah ────────────────────────────────────────────

/// Judul film dan info sesi (layar sempit).
class _SessionInfo extends StatelessWidget {
  const _SessionInfo({required this.movie, required this.showtime});

  final Movie movie;
  final Showtime showtime;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final studio = showtime.studio;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: fColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: fTypography.display.sm,
          ),
          const SizedBox(height: 2),
          Text(
            '${studio.name} · ${_studioTypeLabel(studio)} · '
            '${tanggalSingkat(showtime.startsAt)} · ${formatJam(showtime.startsAt)}',
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
          if (studio.isPremium) ...[
            const SizedBox(height: 8),
            _PremiumStrip(studio: studio),
          ],
        ],
      ),
    );
  }
}

class _MaxSeatsCapsule extends StatelessWidget {
  const _MaxSeatsCapsule({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: fColors.secondary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: fTypography.body.xs2.copyWith(
          fontSize: 11,
          color: fColors.mutedForeground,
        ),
      ),
    );
  }
}

/// Denah yang ikut berubah saat kursi dipilih.
class _SeatMapView extends StatelessWidget {
  const _SeatMapView({required this.controller, required this.studio});

  final SeatController controller;
  final Studio studio;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final seats = controller.seats.toList();
      final selectedSeatIds = controller.selectedSeatIds.toSet();
      return SeatMap(
        seats: seats,
        columnCount: studio.colsCount,
        selectedSeatIds: selectedSeatIds,
        onSeatTap: controller.toggleSeat,
      );
    });
  }
}

/// Kartu denah di layar lebar.
class _SeatPanel extends StatelessWidget {
  const _SeatPanel({required this.controller, required this.studio});

  final SeatController controller;
  final Studio studio;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 560),
            child: ScreenArc(),
          ),
          const SizedBox(height: 20),
          const SeatLegend(),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: _SeatMapView(controller: controller, studio: studio),
          ),
          const SizedBox(height: 16),
          Text(
            controller.maxSeatsLabel,
            style: fTypography.body.xs2.copyWith(
              fontSize: 11,
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Ringkasan pesanan ────────────────────────────────────────────────

/// Bar bawah di layar sempit: kursi dipilih, subtotal, tombol lanjut.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.controller});

  final SeatController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(top: BorderSide(color: fColors.border)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 20,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final selectedSeats = controller.selectedSeats;
          final ticketTotal = controller.ticketTotal;
          final unitPrice = controller.unitPrice;
          final noticeMessage = controller.noticeMessage.value;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (noticeMessage != null) _NoticeText(noticeMessage),
              Row(
                children: [
                  Text(
                    '${capitalize(controller.seatNoun)} dipilih:',
                    style: fTypography.body.xs2.copyWith(
                      color: fColors.mutedForeground,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: selectedSeats.isEmpty
                        ? Text(
                            'Belum ada',
                            style: fTypography.body.xs2.copyWith(
                              fontStyle: FontStyle.italic,
                              color: fColors.mutedForeground,
                            ),
                          )
                        : Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final seat in selectedSeats)
                                _SeatChip(label: seat.label),
                            ],
                          ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${formatRupiah(unitPrice)} / ${controller.seatNoun}',
                    style: fTypography.body.xs2.copyWith(
                      fontSize: 11,
                      color: fColors.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SUBTOTAL',
                        style: fTypography.body.xs2.copyWith(
                          fontSize: 11,
                          letterSpacing: 0.5,
                          color: fColors.mutedForeground,
                        ),
                      ),
                      Text(
                        formatRupiah(ticketTotal),
                        style: fTypography.display.lg,
                      ),
                    ],
                  ),
                  const Spacer(),
                  _ContinueButton(
                    controller: controller,
                    height: 48,
                    showArrow: true,
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Kartu "Ringkasan Pesanan" di kolom kanan layar lebar.
class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.controller,
    required this.movie,
    required this.showtime,
  });

  final SeatController controller;
  final Movie movie;
  final Showtime showtime;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final studio = showtime.studio;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ringkasan Pesanan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: fTypography.display.lg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 72,
                height: 96,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: PosterArt(movie),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: fTypography.display.sm,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${movie.genre} · ${formatDurasi(movie.durationMin)}',
                      style: fTypography.body.xs2.copyWith(
                        color: fColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _InfoRow(
            label: 'Studio',
            value: studio.name,
            badge: _StudioTypeTag(studio: studio),
          ),
          const SizedBox(height: 8),
          _InfoRow(
            label: 'Jadwal',
            value:
                '${tanggalSingkat(showtime.startsAt)} · ${formatJam(showtime.startsAt)}',
          ),
          const SizedBox(height: 16),
          Obx(() {
            final selectedSeats = controller.selectedSeats;
            final ticketTotal = controller.ticketTotal;
            final noticeMessage = controller.noticeMessage.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${capitalize(controller.seatNoun)} Dipilih (${selectedSeats.length})',
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (selectedSeats.isEmpty)
                  Text(
                    'Belum ada ${controller.seatNoun} dipilih',
                    style: fTypography.body.xs2.copyWith(
                      fontStyle: FontStyle.italic,
                      color: fColors.mutedForeground,
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final seat in selectedSeats)
                        _SeatChip(
                          label: seat.label,
                          onRemove: () => controller.removeSeat(seat.id),
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                Container(height: 1, color: fColors.border),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${selectedSeats.length} ${controller.seatNoun} × ${formatRupiah(showtime.price)}',
                        style: fTypography.body.xs2,
                      ),
                    ),
                    Text(
                      formatRupiah(ticketTotal),
                      style: fTypography.body.xs2.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Subtotal',
                      style: fTypography.body.xs.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatRupiah(ticketTotal),
                      style: fTypography.display.lg.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Biaya layanan dihitung di langkah berikutnya.',
                  style: fTypography.body.xs2.copyWith(
                    fontSize: 11,
                    color: fColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 16),
                if (noticeMessage != null) _NoticeText(noticeMessage),
                _ContinueButton(
                  controller: controller,
                  height: 48,
                  isFullWidth: true,
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.badge});

  final String label;
  final String value;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Row(
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: fTypography.body.xs2.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (badge != null) ...[const SizedBox(width: 8), badge!],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SeatChip extends StatelessWidget {
  const _SeatChip({required this.label, this.onRemove});

  final String label;

  /// Kalau diisi, chip punya tombol silang untuk membatalkan kursi.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;
    final isRemovable = onRemove != null;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isRemovable ? 10 : 8,
        vertical: isRemovable ? 4 : 2,
      ),
      decoration: BoxDecoration(
        color: fCustomColors.success,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: fTypography.body.xs2.copyWith(
              fontWeight: FontWeight.w600,
              color: fColors.primaryForeground,
            ),
          ),
          if (isRemovable) ...[
            const SizedBox(width: 6),
            Semantics(
              label: 'Batalkan kursi $label',
              button: true,
              child: GestureDetector(
                onTap: onRemove,
                child: Icon(
                  FLucideIcons.x,
                  size: 14,
                  color: fColors.primaryForeground,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoticeText extends StatelessWidget {
  const _NoticeText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        message,
        style: fTypography.body.xs2.copyWith(
          fontWeight: FontWeight.w500,
          color: fColors.destructive,
        ),
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({
    required this.controller,
    required this.height,
    this.isFullWidth = false,
    this.showArrow = false,
  });

  final SeatController controller;
  final double height;
  final bool isFullWidth;
  final bool showArrow;

  Future<void> _submit(BuildContext context) async {
    final bookingCode = await controller.holdSeats();
    if (bookingCode != null && context.mounted) {
      context.go('/checkout/$bookingCode');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final isEnabled = controller.canContinue;
      final contentColor = isEnabled
          ? fColors.primaryForeground
          : fColors.mutedForeground;

      return SizedBox(
        height: height,
        width: isFullWidth ? double.infinity : null,
        child: Material(
          color: isEnabled ? fColors.primary : fColors.muted,
          borderRadius: BorderRadius.circular(isFullWidth ? 12 : 14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isEnabled ? () => _submit(context) : null,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isSubmitting ? 'Memproses...' : 'Lanjutkan',
                      style: fTypography.display.sm.copyWith(
                        color: contentColor,
                      ),
                    ),
                    if (showArrow && !isSubmitting) ...[
                      const SizedBox(width: 8),
                      Icon(
                        FLucideIcons.arrowRight,
                        size: 18,
                        color: contentColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Badge Premium + keterangan jumlah kasur (hanya untuk studio premium).
class _PremiumStrip extends StatelessWidget {
  const _PremiumStrip({required this.studio});

  final Studio studio;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const PremiumBadge(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: fColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Hanya ${studio.capacity} ${studio.seatNoun} eksklusif',
            style: fTypography.body.xs2.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: fColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tipe studio di baris "Studio": badge Premium, atau tag abu-abu "Reguler".
class _StudioTypeTag extends StatelessWidget {
  const _StudioTypeTag({required this.studio});

  final Studio studio;

  @override
  Widget build(BuildContext context) {
    if (studio.isPremium) return const PremiumBadge();

    final fColors = context.fColors;
    final fTypography = context.fTypography;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fColors.muted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Reguler',
        style: fTypography.body.xs2.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
