import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

/// Chip jam tayang. Status: tersedia, sisa sedikit, habis, terpilih.
class ShowtimeChip extends StatelessWidget {
  const ShowtimeChip({
    super.key,
    required this.showtime,
    required this.isSelected,
    required this.onTap,
  });

  final Showtime showtime;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    final isSoldOut = showtime.isSoldOut;
    final backgroundColor = isSelected ? fColors.primary : fColors.secondary;
    final timeColor = isSelected
        ? fColors.primaryForeground
        : (isSoldOut ? fColors.mutedForeground : fColors.foreground);

    final String captionText;
    final Color captionColor;
    final FontWeight captionWeight;
    if (isSelected) {
      captionText = showtime.studio.name;
      captionColor = fColors.primaryForeground.withValues(alpha: 0.8);
      captionWeight = FontWeight.w500;
    } else if (isSoldOut) {
      captionText = 'Habis';
      captionColor = fColors.mutedForeground;
      captionWeight = FontWeight.w500;
    } else if (showtime.isFewSeats) {
      captionText = 'Sisa ${showtime.remainingSeats}';
      captionColor = fCustomColors.warning;
      captionWeight = FontWeight.w600;
    } else {
      captionText = formatRupiahSingkat(showtime.price);
      captionColor = fColors.mutedForeground;
      captionWeight = FontWeight.w500;
    }

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isSoldOut ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatJam(showtime.startsAt),
                style: fTypography.body.xs.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: timeColor,
                  decoration: isSoldOut ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                captionText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: fTypography.body.xs2.copyWith(
                  fontSize: 10,
                  fontWeight: captionWeight,
                  color: captionColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu jam tayang di halaman Pilih Jadwal: jam, harga, dan label "Sisa N".
class ShowtimeCard extends StatelessWidget {
  const ShowtimeCard({
    super.key,
    required this.showtime,
    required this.isSelected,
    required this.onTap,
  });

  final Showtime showtime;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    final isSoldOut = showtime.isSoldOut;
    final strikeThrough = isSoldOut ? TextDecoration.lineThrough : null;

    final backgroundColor = isSelected
        ? fColors.primary
        : (isSoldOut ? fCustomColors.seatSold : fColors.background);
    final borderColor = isSelected ? fColors.primary : fColors.border;
    final timeColor = isSelected
        ? fColors.primaryForeground
        : (isSoldOut ? fColors.mutedForeground : fColors.foreground);
    final priceColor = isSelected
        ? fColors.primaryForeground.withValues(alpha: 0.85)
        : fColors.mutedForeground;

    return Material(
      color: backgroundColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: isSoldOut ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    formatJam(showtime.startsAt),
                    style: fTypography.display.sm.copyWith(
                      fontWeight: FontWeight.w700,
                      color: timeColor,
                      decoration: strikeThrough,
                    ),
                  ),
                  if (showtime.isFewSeats) ...[
                    const Spacer(),
                    _FewSeatsBadge(
                      remainingSeats: showtime.remainingSeats,
                      isOnSelectedCard: isSelected,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(showtime.price),
                style: fTypography.body.xs2.copyWith(
                  color: priceColor,
                  decoration: strikeThrough,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FewSeatsBadge extends StatelessWidget {
  const _FewSeatsBadge({
    required this.remainingSeats,
    required this.isOnSelectedCard,
  });

  final int remainingSeats;
  final bool isOnSelectedCard;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    final backgroundColor = isOnSelectedCard
        ? const Color(0x33FFFFFF)
        : fCustomColors.warning.withValues(alpha: 0.15);
    final textColor = isOnSelectedCard
        ? fColors.primaryForeground
        : fCustomColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Sisa $remainingSeats',
        style: fTypography.body.xs2.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
