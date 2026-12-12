import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

class AgeBadge extends StatelessWidget {
  const AgeBadge(this.rating, {super.key});

  final String rating;

  @override
  Widget build(BuildContext context) {
    final fCustomColors = context.fCustomColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: fCustomColors.accent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        rating,
        style: AppText.titleSm.copyWith(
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
    if (releaseDate == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xB30A0A0A),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        tanggalPendek(releaseDate!),
        style: AppText.labelSm.copyWith(
          fontSize: 11,
          color: const Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}
