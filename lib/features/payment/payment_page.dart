import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'payment_controller.dart';

Future<void> _pay(BuildContext context, PaymentController controller) async {
  final paidOrder = await controller.payOrder();
  if (paidOrder != null && context.mounted) {
    context.go('/tiket/${paidOrder.bookingCode}', extra: paidOrder);
  }
}

/// "Batalkan Pesanan": lewat dialog keluar, yang membatalkan pesanan.
void _cancel(BuildContext context) {
  navigateWithLeaveGuard(context, () => context.go('/'));
}

class PaymentPage extends StatelessWidget {
  const PaymentPage({
    super.key,
    required this.bookingCode,
    required this.method,
  });

  final String bookingCode;
  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentController>(
      init: PaymentController(bookingCode: bookingCode, method: method),
      tag: 'payment_$bookingCode',
      builder: (controller) => Obx(() {
        final errorMessage = controller.errorMessage.value;
        final isLoading = controller.isLoading.value;
        final order = controller.order.value;
        final movie = controller.movie.value;

        if (errorMessage != null) {
          return ErrorState(
            message: errorMessage,
            onRetry: controller.load,
            secondaryLabel: 'Kembali ke Beranda',
            onSecondary: () => context.go('/'),
          );
        }
        if (isLoading || order == null || movie == null) {
          return const Center(child: FCircularProgress());
        }
        return Breakpoints.isTwoColumn(context)
            ? _TwoColumnLayout(
                controller: controller,
                order: order,
                movie: movie,
              )
            : _SingleColumnLayout(
                controller: controller,
                order: order,
                movie: movie,
              );
      }),
    );
  }
}

// ── Tata letak ───────────────────────────────────────────────────────

class _SingleColumnLayout extends StatelessWidget {
  const _SingleColumnLayout({
    required this.controller,
    required this.order,
    required this.movie,
  });

  final PaymentController controller;
  final BookingOrder order;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PageTitleBar(
          title: 'Pembayaran',
          onBack: () => context.go(controller.checkoutLocation),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CountdownPill(controller: controller),
                const SizedBox(height: 12),
                const _StatusStepper(),
                const SizedBox(height: 12),
                _PayCard(controller: controller, order: order, isWide: false),
                const SizedBox(height: 12),
                _OrderCard(order: order, movie: movie),
                const SizedBox(height: 12),
                _HowToPayCard(method: controller.method),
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
    required this.order,
    required this.movie,
  });

  final PaymentController controller;
  final BookingOrder order;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.go(controller.checkoutLocation),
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
              Text('Pembayaran', style: fTypography.display.lg),
              const SizedBox(height: 16),
              _StatusBar(controller: controller),
              const SizedBox(height: 16),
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
                            _PayCard(
                              controller: controller,
                              order: order,
                              isWide: true,
                            ),
                            const SizedBox(height: 16),
                            _HowToPayCard(method: controller.method),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(
                      width: 376,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _OrderCard(
                          order: order,
                          movie: movie,
                          actions: _PayActions(controller: controller),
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

// ── Status dan countdown ─────────────────────────────────────────────

/// Layar lebar: stepper di kiri (lebarnya dibatasi), countdown di kanan.
class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.controller});

  final PaymentController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 520),
                child: _StatusStepper(),
              ),
            ),
          ),
          const SizedBox(width: 24),
          Container(width: 1, height: 48, color: fColors.border),
          const SizedBox(width: 24),
          _CountdownBlock(controller: controller),
        ],
      ),
    );
  }
}

class _StatusStepper extends StatelessWidget {
  const _StatusStepper();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepNode(
          icon: Icons.check_circle,
          iconColor: fCustomColors.success,
          label: 'Pesanan dibuat',
          labelColor: fColors.foreground,
        ),
        _StepConnector(color: fCustomColors.success.withValues(alpha: 0.4)),
        _StepNode(
          icon: Icons.schedule,
          iconColor: fCustomColors.warning,
          label: 'Menunggu pembayaran',
          labelColor: fColors.primary,
          isBold: true,
        ),
        _StepConnector(color: fColors.border),
        _StepNode(
          icon: Icons.radio_button_unchecked,
          iconColor: fColors.mutedForeground,
          label: 'Lunas',
          labelColor: fColors.mutedForeground,
        ),
      ],
    );
  }
}

class _StepNode extends StatelessWidget {
  const _StepNode({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.labelColor,
    this.isBold = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final fTypography = context.fTypography;

    return SizedBox(
      width: 88,
      child: Column(
        children: [
          Icon(icon, size: 24, color: iconColor),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: fTypography.body.xs2.copyWith(
              fontSize: 11,
              height: 1.25,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepConnector extends StatelessWidget {
  const _StepConnector({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    // Atas 11px: sejajar dengan titik tengah ikon (tinggi 24px).
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(top: 11),
        child: Container(height: 2, color: color),
      ),
    );
  }
}

/// Layar sempit: pil countdown selebar layar.
class _CountdownPill extends StatelessWidget {
  const _CountdownPill({required this.controller});

  final PaymentController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final countdown = controller.countdown;
      final isExpired = countdown.isExpired.value;
      final isUrgent = countdown.isTimeRunningOut;
      final timeLabel = countdown.label;
      final color = (isExpired || isUrgent)
          ? fColors.destructive
          : fCustomColors.warning;

      return GestureDetector(
        onTap: isExpired
            ? () => context.go(controller.seatSelectionLocation)
            : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            border: Border.all(color: color.withValues(alpha: 0.25)),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isExpired
                      ? 'Waktu habis · Pilih kursi lagi'
                      : 'Selesaikan pembayaran dalam',
                  style: fTypography.body.xs2.copyWith(
                    fontWeight: isExpired ? FontWeight.w600 : FontWeight.w500,
                    color: isExpired ? color : fColors.foreground,
                  ),
                ),
              ),
              Text(
                timeLabel,
                style: fTypography.display.sm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// Layar lebar: label kecil di atas, waktu besar di bawah.
class _CountdownBlock extends StatelessWidget {
  const _CountdownBlock({required this.controller});

  final PaymentController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final countdown = controller.countdown;
      final isExpired = countdown.isExpired.value;
      final isUrgent = countdown.isTimeRunningOut;
      final timeLabel = countdown.label;
      final color = (isExpired || isUrgent)
          ? fColors.destructive
          : fCustomColors.warning;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isExpired
                ? 'Waktu pembayaran habis'
                : 'Selesaikan pembayaran dalam',
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 2),
          if (isExpired)
            GestureDetector(
              onTap: () => context.go(controller.seatSelectionLocation),
              child: Text(
                'Pilih kursi lagi',
                style: fTypography.display.sm.copyWith(color: color),
              ),
            )
          else
            Text(
              timeLabel,
              style: fTypography.display.xl2.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
        ],
      );
    });
  }
}

// ── Kartu pembayaran ─────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = 20});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

/// Total pembayaran + QRIS atau detail rekening.
class _PayCard extends StatelessWidget {
  const _PayCard({
    required this.controller,
    required this.order,
    required this.isWide,
  });

  final PaymentController controller;
  final BookingOrder order;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final amountStyle =
        (isWide ? fTypography.display.xl3 : fTypography.display.xl2).copyWith(
          fontWeight: FontWeight.w700,
          height: 1.2,
          color: fColors.primary,
        );

    return _Card(
      padding: isWide ? 24 : 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Pembayaran',
                      style: fTypography.body.xs2.copyWith(
                        color: fColors.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(formatRupiah(order.totalAmount), style: amountStyle),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CopyButton(text: '${order.totalAmount}'),
            ],
          ),
          const SizedBox(height: 20),
          Container(height: 1, color: fColors.border),
          const SizedBox(height: 20),
          if (controller.method == PaymentMethod.qris)
            const _QrisSection()
          else
            const _BankSection(),
        ],
      ),
    );
  }
}

class _QrisSection extends StatelessWidget {
  const _QrisSection();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Scan QRIS',
          style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: fColors.background,
            border: Border.all(color: fColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                width: 220,
                height: 220,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  border: Border.all(color: fColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.asset(
                  PaymentConfig.qrisAssetPath,
                  fit: BoxFit.contain,
                  semanticLabel: 'Kode QRIS',
                  errorBuilder: (context, error, stackTrace) =>
                      const _QrisPlaceholder(),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'QRIS (Simulasi)',
                style: fTypography.display.sm.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Scan kode QR untuk membayar',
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

/// Tampil kalau gambar QRIS belum ada di assets.
class _QrisPlaceholder extends StatelessWidget {
  const _QrisPlaceholder();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [Image.asset(PaymentConfig.qrisAssetPath)],
    );
  }
}

class _BankSection extends StatelessWidget {
  const _BankSection();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Transfer ke',
          style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: fColors.background,
            border: Border.all(color: fColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(PaymentConfig.bankName, style: fTypography.display.sm),
              const SizedBox(height: 12),
              Text(
                'Nomor rekening',
                style: fTypography.body.xs2.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      PaymentConfig.accountNumber,
                      style: fTypography.display.lg.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const CopyButton(text: PaymentConfig.accountNumber),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'a.n. ${PaymentConfig.accountHolder}',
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

class _HowToPayCard extends StatelessWidget {
  const _HowToPayCard({required this.method});

  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final fTypography = context.fTypography;

    final steps = method == PaymentMethod.qris
        ? const [
            'Buka aplikasi e-wallet atau m-banking kamu.',
            'Scan kode QRIS dan bayar sesuai jumlah total.',
            'Tekan "Saya Sudah Bayar" untuk mengaktifkan tiket.',
          ]
        : const [
            'Salin nomor rekening dan jumlah total.',
            'Transfer sesuai jumlah total.',
            'Tekan "Saya Sudah Bayar" untuk mengaktifkan tiket.',
          ];

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Cara Bayar', style: fTypography.display.sm),
          const SizedBox(height: 12),
          for (var index = 0; index < steps.length; index++) ...[
            if (index > 0) const SizedBox(height: 6),
            Text('${index + 1}. ${steps[index]}', style: fTypography.body.xs),
          ],
        ],
      ),
    );
  }
}

// ── Ringkasan pesanan dan aksi ───────────────────────────────────────

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.movie, this.actions});

  final BookingOrder order;
  final Movie movie;

  /// Tombol bayar dan batal (layar lebar). Di layar sempit ada di bar bawah.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pesanan Kamu', style: fTypography.display.sm),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 84,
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
                      order.movieTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: fTypography.display.sm,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.genre} · ${formatDurasi(order.durationMin)}',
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
          Container(height: 1, color: fColors.border),
          const SizedBox(height: 16),
          InfoRow(
            label: 'Studio',
            value: order.studioName,
            badge: StudioTypeTag(isPremium: order.isPremium),
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Jadwal',
            value:
                '${tanggalSingkat(order.startsAt)} · ${formatJam(order.startsAt)}',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                capitalize(order.seatNoun),
                style: fTypography.body.xs2.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final seatLabel in order.seatLabels)
                        _SeatChip(label: seatLabel),
                      Text(
                        '· ${order.seatCount} tiket',
                        style: fTypography.body.xs2.copyWith(
                          color: fColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (actions != null) ...[
            const SizedBox(height: 16),
            Container(height: 1, color: fColors.border),
            const SizedBox(height: 16),
            actions!,
          ],
        ],
      ),
    );
  }
}

class _SeatChip extends StatelessWidget {
  const _SeatChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: fTypography.body.xs2.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Catatan simulasi, tombol "Saya Sudah Bayar", dan "Batalkan Pesanan".
class _PayActions extends StatelessWidget {
  const _PayActions({required this.controller});

  final PaymentController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Obx(() {
          final noticeMessage = controller.noticeMessage.value;
          return noticeMessage == null
              ? const SizedBox.shrink()
              : NoticeText(noticeMessage);
        }),
        Text(
          'Pembayaran disimulasikan. Tiket aktif setelah kamu menekan tombol ini.',
          textAlign: TextAlign.center,
          style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
        ),
        const SizedBox(height: 12),
        _PayButton(controller: controller),
        const SizedBox(height: 4),
        Center(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _cancel(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Batalkan Pesanan',
                style: fTypography.body.xs.copyWith(
                  fontWeight: FontWeight.w500,
                  color: fColors.destructive,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PayButton extends StatelessWidget {
  const _PayButton({required this.controller});

  final PaymentController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final isPaying = controller.isPaying.value;
      final isExpired = controller.countdown.isExpired.value;
      final isEnabled = controller.canPay;
      final contentColor = isEnabled
          ? fColors.primaryForeground
          : fColors.mutedForeground;
      final label = isExpired
          ? 'Waktu Habis'
          : (isPaying ? 'Memproses...' : 'Saya Sudah Bayar');

      return SizedBox(
        height: 48,
        child: Material(
          color: isEnabled ? fColors.primary : fColors.muted,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isEnabled ? () => _pay(context, controller) : null,
            child: Center(
              child: Text(
                label,
                style: fTypography.display.sm.copyWith(color: contentColor),
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Bar bawah di layar sempit.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.controller});

  final PaymentController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
      child: SafeArea(top: false, child: _PayActions(controller: controller)),
    );
  }
}
