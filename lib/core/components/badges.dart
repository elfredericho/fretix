import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

class AgeBadge extends StatelessWidget {
  const AgeBadge(this.rating, {super.key});

  final String rating;

  @override
  Widget build(BuildContext context) {
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: fCustomColors.accent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        rating,
        style: fTypography.display.sm.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fCustomColors.onAccent,
        ),
      ),
    );
  }
}

class ReleaseDateBadge extends StatelessWidget {
  const ReleaseDateBadge(this.releaseDate, {super.key});

  final DateTime? releaseDate;

  @override
  Widget build(BuildContext context) {
    final fTypography = context.fTypography;
    if (releaseDate == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xB30A0A0A),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        tanggalPendek(releaseDate!),
        style: fTypography.body.xs2.copyWith(
          fontSize: 11,
          color: const Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}

/// Pil "Premium": cobalt dengan bintang kuning (sesuai design system).
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key, this.label = 'Premium Lounge'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fColors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 12, color: fCustomColors.accent),
          const SizedBox(width: 4),
          Text(
            label,
            style: fTypography.body.xs2.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: fColors.primaryForeground,
            ),
          ),
        ],
      ),
    );
  }
}
