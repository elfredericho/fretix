import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart' show MobileScanner;

import 'ticket_check_model.dart';
import 'ticket_validation_controller.dart';

const Color _white = Color(0xFFFFFFFF);

class TicketValidationPage extends StatelessWidget {
  const TicketValidationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < Breakpoints.desktop;

    return GetBuilder<TicketValidationController>(
      init: TicketValidationController(),
      builder: (controller) => SingleChildScrollView(
        padding: EdgeInsets.all(isCompact ? 16 : 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Hasil di paling atas supaya langsung terlihat setelah scan.
                      _ResultArea(controller: controller, isCompact: true),
                      _ScannerCard(controller: controller, isCompact: true),
                      const SizedBox(height: 16),
                      _ManualCard(controller: controller),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 440,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _ScannerCard(
                              controller: controller,
                              isCompact: false,
                            ),
                            const SizedBox(height: 24),
                            _ManualCard(controller: controller),
                          ],
                        ),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        child: _ResultArea(
                          controller: controller,
                          isCompact: false,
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

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color ?? fColors.secondary,
        border: Border.all(color: borderColor ?? fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

// ── Pemindai ─────────────────────────────────────────────────────────

class _ScannerCard extends StatelessWidget {
  const _ScannerCard({required this.controller, required this.isCompact});

  final TicketValidationController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return _CardShell(
      padding: EdgeInsets.all(isCompact ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (!isCompact) ...[
                Icon(
                  Icons.photo_camera_outlined,
                  size: 20,
                  color: fColors.primary,
                ),
                const SizedBox(width: 8),
              ],
              Text('Scan QR E-Tiket', style: fTypography.display.sm),
            ],
          ),
          const SizedBox(height: 14),
          AspectRatio(
            aspectRatio: isCompact ? 1 : 4 / 3,
            child: _Viewfinder(controller: controller),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Text(
              controller.isCameraOn.value
                  ? 'Arahkan kamera ke QR e-tiket'
                  : 'Kamera mati. Nyalakan hanya saat akan memindai.',
              textAlign: TextAlign.center,
              style: fTypography.body.xs2.copyWith(
                fontSize: 13,
                color: fColors.mutedForeground,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _CameraButton(controller: controller, isCompact: isCompact),
        ],
      ),
    );
  }
}

class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.controller});

  final TicketValidationController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: fColors.foreground,
        child: Obx(() {
          final isOn = controller.isCameraOn.value;
          final isStarting = controller.isStartingCamera.value;

          return Stack(
            fit: StackFit.expand,
            children: [
              if (isOn)
                MobileScanner(
                  controller: controller.scanner,
                  onDetect: controller.onDetect,
                ),
              _ScanFrame(isActive: isOn && !isStarting),
              if (!isOn || isStarting)
                _ViewfinderOverlay(controller: controller),
            ],
          );
        }),
      ),
    );
  }
}

/// Isi viewfinder saat kamera mati, sedang dibuka, atau sedang memeriksa.
class _ViewfinderOverlay extends StatelessWidget {
  const _ViewfinderOverlay({required this.controller});

  final TicketValidationController controller;

  @override
  Widget build(BuildContext context) {
    final fTypography = context.fTypography;

    final isStarting = controller.isStartingCamera.value;
    final isChecking = controller.isChecking.value;
    final hasError = controller.hasCameraError.value;
    final message = controller.cameraMessage.value;

    final String title;
    String? subtitle;
    Widget icon;

    if (isStarting) {
      title = 'Membuka kamera...';
      icon = const _DarkSpinner();
    } else if (isChecking) {
      title = 'Memeriksa tiket...';
      icon = const _DarkSpinner();
    } else if (hasError) {
      title = 'Kamera tidak tersedia';
      subtitle = message;
      icon = Icon(
        Icons.error_outline,
        size: 40,
        color: _white.withValues(alpha: 0.9),
      );
    } else {
      title = 'Kamera nonaktif';
      subtitle = message ?? 'Tekan tombol di bawah untuk mulai memindai.';
      icon = Icon(
        Icons.qr_code_2,
        size: 48,
        color: _white.withValues(alpha: 0.35),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: fTypography.body.xs.copyWith(
                fontWeight: FontWeight.w600,
                color: _white,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: fTypography.body.xs2.copyWith(
                  color: _white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DarkSpinner extends StatelessWidget {
  const _DarkSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 32,
      height: 32,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: _white),
    );
  }
}

/// Bingkai sudut putih, plus garis pindai yang bergerak saat kamera aktif.
class _ScanFrame extends StatefulWidget {
  const _ScanFrame({required this.isActive});

  final bool isActive;

  @override
  State<_ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<_ScanFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(_ScanFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    if (widget.isActive) {
      if (!_animation.isAnimating) _animation.repeat(reverse: true);
    } else {
      _animation
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = (constraints.biggest.shortestSide * 0.7)
              .clamp(120.0, 260.0)
              .toDouble();

          return SizedBox(
            width: side,
            height: side,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: const _BracketPainter()),
                ),
                if (widget.isActive)
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: AnimatedBuilder(
                        animation: _animation,
                        builder: (context, child) => Align(
                          alignment: Alignment(
                            0,
                            -1 +
                                2 *
                                    Curves.easeInOut.transform(
                                      _animation.value,
                                    ),
                          ),
                          child: child,
                        ),
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB9C3FF),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFB9C3FF)
                                    .withValues(alpha: 0.9),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  const _BracketPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const length = 28.0;
    const radius = 8.0;
    final width = size.width;
    final height = size.height;

    final paint = Paint()
      ..color = _white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      // kiri atas
      ..moveTo(0, length)
      ..lineTo(0, radius)
      ..arcToPoint(
        const Offset(radius, 0),
        radius: const Radius.circular(radius),
      )
      ..lineTo(length, 0)
      // kanan atas
      ..moveTo(width - length, 0)
      ..lineTo(width - radius, 0)
      ..arcToPoint(Offset(width, radius), radius: const Radius.circular(radius))
      ..lineTo(width, length)
      // kanan bawah
      ..moveTo(width, height - length)
      ..lineTo(width, height - radius)
      ..arcToPoint(
        Offset(width - radius, height),
        radius: const Radius.circular(radius),
      )
      ..lineTo(width - length, height)
      // kiri bawah
      ..moveTo(length, height)
      ..lineTo(radius, height)
      ..arcToPoint(
        Offset(0, height - radius),
        radius: const Radius.circular(radius),
      )
      ..lineTo(0, height - length);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BracketPainter oldDelegate) => false;
}

class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.controller, required this.isCompact});

  final TicketValidationController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final isOn = controller.isCameraOn.value;
      final isStarting = controller.isStartingCamera.value;
      final isDisabled = isStarting || controller.isChecking.value;
      final hasPrevious =
          controller.result.value != null ||
          controller.errorMessage.value != null;

      final label = isStarting
          ? 'Membuka kamera...'
          : isOn
          ? 'Matikan Kamera'
          : hasPrevious
          ? 'Scan Tiket Berikutnya'
          : 'Aktifkan Kamera';
      final icon = isOn
          ? Icons.videocam_off_outlined
          : Icons.photo_camera_outlined;
      final contentColor = isDisabled
          ? fColors.mutedForeground
          : (isOn ? fColors.destructive : fColors.foreground);

      return SizedBox(
        height: isCompact ? 48 : 44,
        child: Material(
          color: fColors.background,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: fColors.border),
          ),
          child: InkWell(
            onTap: isDisabled ? null : controller.toggleCamera,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: contentColor),
                const SizedBox(width: 8),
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
      );
    });
  }
}

// ── Input manual ─────────────────────────────────────────────────────

class _ManualCard extends StatelessWidget {
  const _ManualCard({required this.controller});

  final TicketValidationController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return _CardShell(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Container(height: 1, color: fColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'atau masukkan kode booking',
                  style: fTypography.body.xs2.copyWith(
                    color: fColors.mutedForeground,
                  ),
                ),
              ),
              Expanded(child: Container(height: 1, color: fColors.border)),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => LabeledTextField(
              label: 'Kode Booking',
              hintText: 'FTX-XXXXX',
              textController: controller.codeController,
              errorText: controller.codeError.value,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\- ]')),
              ],
              onChanged: (_) => controller.codeError.value = null,
              onSubmitted: (_) => controller.submitManual(),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final isDisabled = controller.isChecking.value;

            return SizedBox(
              height: 48,
              child: Material(
                color: isDisabled ? fColors.muted : fColors.primary,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: isDisabled ? null : controller.submitManual,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 20,
                        color: isDisabled
                            ? fColors.mutedForeground
                            : fColors.primaryForeground,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Validasi',
                        style: fTypography.body.xs.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDisabled
                              ? fColors.mutedForeground
                              : fColors.primaryForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ── Hasil ────────────────────────────────────────────────────────────

class _ResultArea extends StatelessWidget {
  const _ResultArea({required this.controller, required this.isCompact});

  final TicketValidationController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ticket = controller.result.value;
      final errorMessage = controller.errorMessage.value;
      final notice = controller.notice.value;

      final (String key, Widget? card) = controller.isChecking.value
          ? ('checking', const _CheckingCard())
          : ticket != null
          ? (
              'result-${ticket.bookingCode}-${ticket.status.name}',
              _ResultCard(
                ticket: ticket,
                isCompact: isCompact,
                isResetting: controller.isResetting.value,
                onReset: controller.resetTicket,
              ),
            )
          : errorMessage != null
          ? (
              'error',
              _ErrorCard(message: errorMessage, onRetry: controller.retryCheck),
            )
          : notice != null
          ? ('notice', _NoticeCard(message: notice))
          : ('idle', isCompact ? null : const _IdleCard());

      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: card == null
            ? const SizedBox.shrink(key: ValueKey('none'))
            : Padding(
                key: ValueKey(key),
                padding: EdgeInsets.only(bottom: isCompact ? 16 : 0),
                child: card,
              ),
      );
    });
  }
}

class _IdleCard extends StatelessWidget {
  const _IdleCard();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return _CardShell(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: [
          Icon(Icons.qr_code_scanner, size: 40, color: fColors.mutedForeground),
          const SizedBox(height: 12),
          Text('Hasil validasi muncul di sini', style: fTypography.display.sm),
          const SizedBox(height: 4),
          Text(
            'Scan QR e-tiket atau masukkan kode booking.',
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

class _CheckingCard extends StatelessWidget {
  const _CheckingCard();

  @override
  Widget build(BuildContext context) {
    final fTypography = context.fTypography;

    return _CardShell(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(width: 20, height: 20, child: FCircularProgress()),
          const SizedBox(width: 12),
          Text('Memeriksa tiket...', style: fTypography.body.xs),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return _CardShell(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.restart_alt, size: 20, color: fColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: fTypography.body.xs2)),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    return _CardShell(
      color: fColors.background,
      borderColor: fCustomColors.warning,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.wifi_off_outlined,
                size: 24,
                color: fCustomColors.warning,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gagal memeriksa tiket',
                      style: fTypography.display.sm,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: fTypography.body.xs2.copyWith(
                        color: fColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SmallButton(icon: Icons.refresh, label: 'Coba Lagi', onTap: onRetry),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.ticket,
    required this.isCompact,
    required this.isResetting,
    required this.onReset,
  });

  final TicketCheck ticket;
  final bool isCompact;
  final bool isResetting;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return switch (ticket.status) {
      TicketCheckStatus.valid => _ValidCard(
        ticket: ticket,
        isCompact: isCompact,
      ),
      TicketCheckStatus.used => _UsedCard(
        ticket: ticket,
        isCompact: isCompact,
        isResetting: isResetting,
        onReset: onReset,
      ),
      TicketCheckStatus.invalid => _InvalidCard(
        ticket: ticket,
        isCompact: isCompact,
      ),
    };
  }
}

class _ValidCard extends StatelessWidget {
  const _ValidCard({required this.ticket, required this.isCompact});

  final TicketCheck ticket;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final startsAt = ticket.startsAt;
    final isOtherDay = startsAt != null && !isSameDay(startsAt, DateTime.now());

    return _CardShell(
      color: fColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ResultHeader(
            color: context.fCustomColors.success,
            icon: Icons.check_circle,
            title: 'Tiket Valid',
            chip: 'Silakan masuk studio',
            isCompact: isCompact,
          ),
          Padding(
            padding: EdgeInsets.all(isCompact ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isOtherDay) ...[
                  _ScheduleWarning(
                    message:
                        'Jadwal tiket ini ${tanggalSingkat(startsAt)}, bukan hari ini.',
                  ),
                  const SizedBox(height: 16),
                ],
                _DetailList(
                  isCompact: isCompact,
                  rows: [
                    _DetailRow(
                      label: 'Kode Booking',
                      value: ticket.bookingCode,
                      isStrong: true,
                    ),
                    _DetailRow(
                      label: 'Pemesan',
                      value: ticket.buyerName ?? '-',
                    ),
                    _DetailRow(label: 'Film', value: ticket.movieTitle ?? '-'),
                    _DetailRow(
                      label: 'Studio',
                      value: ticket.studioLabel ?? '-',
                    ),
                    _DetailRow(
                      label: 'Jadwal',
                      value: startsAt == null
                          ? '-'
                          : '${tanggalSingkat(startsAt)} · ${formatJam(startsAt)}',
                    ),
                    _DetailRow(
                      label: ticket.seatNoun,
                      chips: ticket.seatLabels,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UsedCard extends StatelessWidget {
  const _UsedCard({
    required this.ticket,
    required this.isCompact,
    required this.isResetting,
    required this.onReset,
  });

  final TicketCheck ticket;
  final bool isCompact;
  final bool isResetting;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final startsAt = ticket.startsAt;
    final usedAt = ticket.usedAt;
    final usedLabel = usedAt == null
        ? null
        : (isSameDay(usedAt, DateTime.now())
              ? 'pukul ${formatJam(usedAt)}'
              : formatTanggalJam(usedAt));

    return _CardShell(
      color: fColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ResultHeader(
            color: fColors.destructive,
            icon: Icons.cancel,
            title: 'Tiket Sudah Digunakan',
            isCompact: isCompact,
          ),
          Padding(
            padding: EdgeInsets.all(isCompact ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DetailList(
                  isCompact: isCompact,
                  rows: [
                    _DetailRow(
                      label: 'Kode Booking',
                      value: ticket.bookingCode,
                      isStrong: true,
                    ),
                    _DetailRow(
                      label: 'Pemesan',
                      value: ticket.buyerName ?? '-',
                    ),
                    _DetailRow(label: 'Film', value: ticket.movieTitle ?? '-'),
                    _DetailRow(
                      label: 'Jadwal',
                      value: startsAt == null
                          ? '-'
                          : '${tanggalSingkat(startsAt)} · ${formatJam(startsAt)}',
                    ),
                  ],
                ),
                if (usedLabel != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 18,
                        color: fColors.destructive,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pertama kali digunakan $usedLabel',
                          style: fTypography.body.xs2.copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: _SmallButton(
                    icon: Icons.restart_alt,
                    label: isResetting ? 'Mereset...' : 'Reset (khusus demo)',
                    onTap: isResetting ? null : onReset,
                    isSubtle: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InvalidCard extends StatelessWidget {
  const _InvalidCard({required this.ticket, required this.isCompact});

  final TicketCheck ticket;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return _CardShell(
      color: fColors.background,
      borderColor: fColors.destructive.withValues(alpha: 0.4),
      padding: EdgeInsets.all(isCompact ? 16 : 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error, size: 24, color: fColors.destructive),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tiket Tidak Valid',
                  style: fTypography.display.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: fColors.destructive,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.message ??
                      'Kode tidak ditemukan atau pesanan belum lunas.',
                  style: fTypography.body.xs2.copyWith(
                    fontSize: 13,
                    color: fColors.mutedForeground,
                  ),
                ),
                if (ticket.bookingCode.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Kode: ${ticket.bookingCode}',
                    style: fTypography.body.xs2.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Header hasil: blok berwarna penuh di desktop, baris ikon di layar sempit.
class _ResultHeader extends StatelessWidget {
  const _ResultHeader({
    required this.color,
    required this.icon,
    required this.title,
    required this.isCompact,
    this.chip,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String? chip;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    if (!isCompact) {
      return Container(
        color: color,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 28, color: _white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: fTypography.display.sm.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: _white,
                ),
              ),
            ),
            if (chip != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  chip!,
                  style: fTypography.body.xs2.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: fTypography.display.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              if (chip != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    chip!,
                    style: fTypography.body.xs2.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: fColors.border),
        ],
      ),
    );
  }
}

class _ScheduleWarning extends StatelessWidget {
  const _ScheduleWarning({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final fTypography = context.fTypography;
    final color = context.fCustomColors.warning;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: fTypography.body.xs2.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailList extends StatelessWidget {
  const _DetailList({required this.rows, required this.isCompact});

  final List<Widget> rows;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          if (index > 0)
            isCompact
                ? const SizedBox(height: 10)
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Container(height: 1, color: fColors.border),
                  ),
          rows[index],
        ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    this.value,
    this.chips,
    this.isStrong = false,
  });

  final String label;
  final String? value;

  /// Daftar kursi, ditampilkan sebagai chip.
  final List<String>? chips;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final seatLabels = chips;
    final Widget content = seatLabels != null
        ? (seatLabels.isEmpty
              ? Text('-', textAlign: TextAlign.end, style: fTypography.body.xs)
              : Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final seat in seatLabels)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: fColors.secondary,
                          border: Border.all(color: fColors.border),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          seat,
                          style: fTypography.body.xs2.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ))
        : Text(
            value ?? '-',
            textAlign: TextAlign.end,
            style: fTypography.body.xs.copyWith(
              fontWeight: isStrong ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: isStrong ? 0.3 : 0,
            ),
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
        ),
        const SizedBox(width: 16),
        Expanded(child: content),
      ],
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSubtle = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// true = tombol teks abu-abu tanpa garis (aksi sekunder).
  final bool isSubtle;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final color = onTap == null
        ? fColors.mutedForeground.withValues(alpha: 0.6)
        : (isSubtle ? fColors.mutedForeground : fColors.foreground);

    return Material(
      color: isSubtle ? const Color(0x00000000) : fColors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: isSubtle ? BorderSide.none : BorderSide(color: fColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: fTypography.body.xs2.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
