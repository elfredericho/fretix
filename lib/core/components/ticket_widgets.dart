import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'badges.dart';
import 'movie_widgets.dart';

/// Kartu e-tiket gaya boarding pass: info film di atas, QR di bawah.
class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.order, this.isLarge = false});

  final BookingOrder order;

  /// Versi layar lebar: poster dan padding lebih besar.
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final padding = isLarge ? 24.0 : 20.0;
    final posterWidth = isLarge ? 96.0 : 80.0;
    final studioLine = '${order.studioName} · ${order.studioTypeLabel}';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(isLarge ? 14 : 20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: posterWidth,
                      height: posterWidth * 1.5,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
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
                    const SizedBox(width: 16),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isLarge) ...[
                              Text(
                                'TIKET ${order.studioTypeLabel.toUpperCase()}',
                                style: fTypography.body.xs2.copyWith(
                                  fontSize: 11,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w600,
                                  color: fColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],
                            Text(
                              order.movieTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: fTypography.display.lg.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              studioLine,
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
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _TicketMeta(
                        label: 'Tanggal',
                        value: tanggalSingkat(order.startsAt),
                      ),
                    ),
                    Expanded(
                      child: _TicketMeta(
                        label: 'Jam',
                        value: formatJam(order.startsAt),
                      ),
                    ),
                    Expanded(
                      child: _TicketMeta(
                        label: capitalize(order.seatNoun),
                        value: order.seatLabels.join(', '),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const _PerforationDivider(),
          Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              children: [
                _QrBox(order: order),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Text(
                      order.bookingCode,
                      style: fTypography.display.lg.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    OrderStatusBadge(order),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  order.isUsed
                      ? 'Tiket ini sudah digunakan'
                      : 'Tunjukkan QR ini di pintu studio',
                  style: fTypography.body.xs2.copyWith(
                    color: fColors.mutedForeground,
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

class _TicketMeta extends StatelessWidget {
  const _TicketMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// QR berisi kode booking (dibaca di halaman Validasi Tiket admin).
class _QrBox extends StatelessWidget {
  const _QrBox({required this.order});

  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      constraints: const BoxConstraints(maxWidth: 232),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Opacity(
        opacity: order.isUsed ? 0.3 : 1,
        child: AspectRatio(
          aspectRatio: 1,
          child: QrImageView(
            data: order.bookingCode,
            backgroundColor: const Color(0xFFFFFFFF),
            eyeStyle: QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: fColors.foreground,
            ),
            dataModuleStyle: QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: fColors.foreground,
            ),
          ),
        ),
      ),
    );
  }
}

/// Garis putus-putus dengan lekukan setengah lingkaran di kedua sisi kartu.
class _PerforationDivider extends StatelessWidget {
  const _PerforationDivider();

  static const double _notchSize = 24;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    Widget notch() => Container(
      width: _notchSize,
      height: _notchSize,
      decoration: BoxDecoration(
        color: fColors.background,
        shape: BoxShape.circle,
        border: Border.all(color: fColors.border),
      ),
    );

    return SizedBox(
      height: _notchSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 20,
            right: 20,
            top: _notchSize / 2 - 1,
            child: SizedBox(
              height: 2,
              width: double.infinity,
              child: CustomPaint(
                painter: _DashedLinePainter(color: fColors.border),
              ),
            ),
          ),
          Positioned(left: -_notchSize / 2, top: 0, child: notch()),
          Positioned(right: -_notchSize / 2, top: 0, child: notch()),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const dashLength = 6.0;
    const gapLength = 4.0;
    final y = size.height / 2;
    var x = 0.0;
    while (x < size.width) {
      final end = x + dashLength > size.width ? size.width : x + dashLength;
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
