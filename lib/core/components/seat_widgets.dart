import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:material_ui/material_ui.dart';

/// Garis lengkung "LAYAR" dengan cahaya lembut.
class ScreenArc extends StatelessWidget {
  const ScreenArc({super.key});

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: 32,
          child: CustomPaint(
            painter: _ScreenArcPainter(color: fColors.primary),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'LAYAR',
          style: fTypography.body.xs2.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.5,
            color: fColors.primary,
          ),
        ),
      ],
    );
  }
}

class _ScreenArcPainter extends CustomPainter {
  const _ScreenArcPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final path = Path()
      ..moveTo(width * 10 / 340, height * 24 / 32)
      ..cubicTo(
        width * 95 / 340,
        height * 10 / 32,
        width * 245 / 340,
        height * 10 / 32,
        width * 330 / 340,
        height * 24 / 32,
      );

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(_ScreenArcPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Legenda: Tersedia, Dipilih, Sudah Dipesan.
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      runSpacing: 8,
      children: [
        _LegendBox(
          label: 'Tersedia',
          color: fCustomColors.seatAvailable,
          borderColor: fColors.primary.withValues(alpha: 0.4),
        ),
        _LegendBox(label: 'Dipilih', color: fCustomColors.success),
        _LegendBox(label: 'Sudah Dipesan', color: fCustomColors.seatBooked),
      ],
    );
  }
}

class _LegendBox extends StatelessWidget {
  const _LegendBox({
    required this.label,
    required this.color,
    this.borderColor,
  });

  final String label;
  final Color color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontSize: 11,
            color: fColors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

/// Satu kursi. Kursi biasa berbentuk kotak, kursi kasur (premium) lebih lebar
/// dengan bantal kecil di sisi kiri.
class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.isSelected,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final Seat seat;
  final bool isSelected;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    final isBooked = seat.isTaken;
    final Color backgroundColor;
    final Color numberColor;
    final Color pillowColor;
    var border = BorderSide.none;

    if (isBooked) {
      backgroundColor = fCustomColors.seatBooked;
      numberColor = fColors.primaryForeground;
      pillowColor = const Color(0x59FFFFFF);
    } else if (isSelected) {
      backgroundColor = fCustomColors.success;
      numberColor = fColors.primaryForeground;
      pillowColor = const Color(0x59FFFFFF);
    } else {
      // Tersedia: tidak diisi warna, cukup outline biru tipis.
      backgroundColor = fCustomColors.seatAvailable;
      numberColor = fColors.primary;
      pillowColor = fColors.primary.withValues(alpha: 0.12);
      border = BorderSide(color: fColors.primary.withValues(alpha: 0.4));
    }

    final stateLabel = isBooked
        ? ', sudah dipesan'
        : (isSelected ? ', dipilih' : '');

    final numberWidget = isBooked
        ? null
        : Text(
            '${seat.seatNumber}',
            style: fTypography.body.xs2.copyWith(
              fontSize: height >= 40 ? 14 : 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: numberColor,
            ),
          );

    return Semantics(
      label: '${seat.isBed ? 'Kasur' : 'Kursi'} ${seat.label}$stateLabel',
      button: !isBooked,
      selected: isSelected,
      excludeSemantics: true,
      child: Material(
        color: backgroundColor,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(seat.isBed ? 12 : 8),
          side: border,
        ),
        child: InkWell(
          onTap: isBooked ? null : onTap,
          hoverColor: fColors.primary.withValues(alpha: 0.08),
          child: SizedBox(
            width: width,
            height: height,
            child: seat.isBed
                ? _BedContent(number: numberWidget, pillowColor: pillowColor)
                : Center(child: numberWidget),
          ),
        ),
      ),
    );
  }
}

/// Denah kursi: baris A, B, C... dengan lorong di tengah. Ukuran kursi
/// menyesuaikan lebar yang tersedia (kursi premium lebih lebar).
class SeatMap extends StatelessWidget {
  const SeatMap({
    super.key,
    required this.seats,
    required this.columnCount,
    required this.selectedSeatIds,
    required this.onSeatTap,
  });

  final List<Seat> seats;
  final int columnCount;
  final Set<int> selectedSeatIds;
  final ValueChanged<Seat> onSeatTap;

  static const double _labelWidth = 24;
  static const double _labelGap = 8;
  static const double _aisleWidth = 20;
  static const double _seatSpacing = 6;
  static const double _rowSpacing = 10;

  @override
  Widget build(BuildContext context) {
    if (seats.isEmpty) return const SizedBox.shrink();

    final isBed = seats.first.isBed;
    final seatsByRow = <String, List<Seat>>{};
    for (final seat in seats) {
      seatsByRow.putIfAbsent(seat.rowLabel, () => []).add(seat);
    }
    final rowLabels = seatsByRow.keys.toList()..sort();
    for (final rowSeats in seatsByRow.values) {
      rowSeats.sort(
        (first, second) => first.seatNumber.compareTo(second.seatNumber),
      );
    }
    final aisleAfterIndex = columnCount ~/ 2;
    final gapCount = columnCount > 2 ? columnCount - 2 : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fixedWidth =
            _labelWidth * 2 +
            _labelGap * 2 +
            _aisleWidth +
            _seatSpacing * gapCount;
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 400.0;
        final rawSeatWidth = ((availableWidth - fixedWidth) / columnCount)
            .floorToDouble();
        final seatWidth = isBed
            ? rawSeatWidth.clamp(52.0, 76.0).toDouble()
            : rawSeatWidth.clamp(28.0, 44.0).toDouble();
        final seatHeight = isBed
            ? (seatWidth * 1.25).floorToDouble()
            : seatWidth;

        // FittedBox: kalau layar sangat sempit, denah mengecil, bukan overflow.
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (
                var rowIndex = 0;
                rowIndex < rowLabels.length;
                rowIndex++
              ) ...[
                if (rowIndex > 0) const SizedBox(height: _rowSpacing),
                _buildRow(
                  rowLabels[rowIndex],
                  seatsByRow[rowLabels[rowIndex]]!,
                  seatWidth,
                  seatHeight,
                  aisleAfterIndex,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(
    String rowLabel,
    List<Seat> rowSeats,
    double seatWidth,
    double seatHeight,
    int aisleAfterIndex,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RowLabel(rowLabel),
        const SizedBox(width: _labelGap),
        for (var index = 0; index < rowSeats.length; index++) ...[
          if (index == aisleAfterIndex)
            const SizedBox(width: _aisleWidth)
          else if (index > 0)
            const SizedBox(width: _seatSpacing),
          SeatTile(
            seat: rowSeats[index],
            isSelected: selectedSeatIds.contains(rowSeats[index].id),
            width: seatWidth,
            height: seatHeight,
            onTap: () => onSeatTap(rowSeats[index]),
          ),
        ],
        const SizedBox(width: _labelGap),
        _RowLabel(rowLabel),
      ],
    );
  }
}

class _RowLabel extends StatelessWidget {
  const _RowLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return SizedBox(
      width: 24,
      child: Center(
        child: Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: fColors.mutedForeground,
          ),
        ),
      ),
    );
  }
}

/// Isi kasur: nomor di tengah, bantal di sisi belakang (jauh dari layar).
class _BedContent extends StatelessWidget {
  const _BedContent({required this.number, required this.pillowColor});

  final Widget? number;
  final Color pillowColor;

  /// 2 bantal berdampingan = kasur untuk 2 orang. Ubah jadi 1 kalau satu
  /// kasur hanya untuk 1 orang.
  static const int _pillowCount = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: Center(child: number)),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Row(
            children: [
              for (var index = 0; index < _pillowCount; index++) ...[
                if (index > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: pillowColor,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
